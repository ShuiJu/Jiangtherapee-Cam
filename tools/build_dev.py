"""Bootstrap a local JCam runtime payload or build a development APK from it."""
import argparse
import copy
import hashlib
import io
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from zipfile import BadZipFile, ZipFile

from build_113 import APKTOOL_SHA, ROOT, assemble, check
from fetch_dependencies import digest
from validate_dev import check_native, find_android, find_jdk


BASE = ROOT / ".cache/runtime-base"
KERNEL = "assets/n7v5/kernels.cl"
N7 = "libJCamN7.so"
LIB = "lib/arm64-v8a/"
QNN = json.loads((ROOT / "third_party/qnn-runtime.json").read_text("utf8"))
EXTRA = {LIB + name: sha for name, sha in QNN["libraries"].items()}
VERSION_NAME = re.compile(r'(android:versionName=")([^"]+)(")')
VERSION_CODE = re.compile(r'(android:versionCode=")([0-9]+)(")')
SEMVER = re.compile(r'^(\d+)\.(\d+)\.(\d+)$')


def manifest_version(xml):
    name = VERSION_NAME.search(xml)
    code = VERSION_CODE.search(xml)
    check(name and code, "Manifest is missing version metadata")
    clean = re.split(r"-dev(?:\.|$)", name.group(2), maxsplit=1)[0]
    semver = SEMVER.fullmatch(clean)
    check(semver, f"Unsupported version name: {name.group(2)}")
    return clean, int(code.group(2)), tuple(map(int, semver.groups()))


def formal_release_manifest():
    """Return the nearest exact vMAJOR.MINOR.PATCH manifest when tags exist."""
    try:
        tag = subprocess.check_output(
            ["git", "describe", "--tags", "--match", "v[0-9]*.[0-9]*.[0-9]*", "--abbrev=0"],
            cwd=ROOT, text=True, stderr=subprocess.DEVNULL,
        ).strip()
    except (OSError, subprocess.CalledProcessError):
        return None
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        return None
    try:
        return subprocess.check_output(
            ["git", "show", f"{tag}:app/AndroidManifest.xml"],
            cwd=ROOT, text=True, stderr=subprocess.DEVNULL,
        )
    except (OSError, subprocess.CalledProcessError):
        return None


def resolve_dev_version(source_xml, release_xml):
    """Resolve a paired next version from the tagged release baseline."""
    current_name, current_code, current_semver = manifest_version(source_xml)
    if release_xml is None:
        # Shallow clones have no tag provenance. The checked-in clean manifest is
        # the explicit next-version source of truth in that case.
        return current_name, current_code
    _, released_code, released_semver = manifest_version(release_xml)
    major, minor, patch = released_semver
    next_semver = (major, minor, patch + 1)
    next_name, next_code = f"{major}.{minor}.{patch + 1}", released_code + 1
    # A source manifest may have pre-incremented either field. Normalize both
    # fields to the paired next value so one cannot lag the released baseline.
    if current_semver <= released_semver or current_semver == next_semver:
        check(current_semver >= released_semver and current_code >= released_code,
              "Manifest version is behind the latest formal release tag")
        check(current_semver <= next_semver and current_code <= next_code,
              "Manifest version metadata is inconsistent")
        return next_name, next_code
    check(current_code > next_code, "Manifest version code lags its version name")
    return current_name, current_code


def development_manifest(target):
    """Write a throwaway dev manifest with the current checkout identity."""
    source = ROOT / "app/AndroidManifest.xml"
    xml = source.read_text("utf8")
    release_xml = formal_release_manifest()
    if release_xml is None:
        print("No reachable formal release tag; using the clean manifest as the next dev baseline")
    base, code = resolve_dev_version(xml, release_xml)
    sha = subprocess.check_output(
        ["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True
    ).strip()
    check(re.fullmatch(r"[0-9a-f]+", sha) is not None, "Invalid git revision")
    name = VERSION_NAME.search(xml)
    version_code = VERSION_CODE.search(xml)
    check(name and version_code, "Manifest is missing version metadata")
    check("-dev" not in name.group(2), "Release manifest must not contain a dev suffix")
    dev_name = f"{base}-dev.{sha}"
    xml = VERSION_NAME.sub(lambda match: match.group(1) + dev_name + match.group(3), xml, count=1)
    xml = VERSION_CODE.sub(lambda match: match.group(1) + str(code) + match.group(3), xml, count=1)
    target.write_text(xml, encoding="utf8")
    return target


def qnn_additions(runtime):
    """Extend only the verified 2.52.0 runtime. Never import the AAR wholesale."""
    cache = ROOT / ".cache/qnn-2.52.0"
    cache.mkdir(parents=True, exist_ok=True)
    aar = cache / QNN["url"].rsplit("/", 1)[1]
    if not aar.is_file():
        with tempfile.TemporaryDirectory(dir=cache) as tmp:
            download = Path(tmp) / aar.name
            with urllib.request.urlopen(QNN["url"], timeout=120) as src, download.open("wb") as dst:
                shutil.copyfileobj(src, dst)
            check(digest(download) == QNN["sha256"], "Invalid QNN runtime download")
            download.replace(aar)
    check(digest(aar) == QNN["sha256"], f"Invalid QNN runtime: {aar}")
    with ZipFile(aar) as vendor, ZipFile(runtime) as base:
        names = ["Htp", "HtpPrepare", "System"]
        names += [f"HtpV{v}{part}" for v in (73, 75, 79, 81) for part in ("Stub", "Skel")]
        for name in names:
            path = LIB + "libQnn" + name + ".so"
            check(base.read(path) == vendor.read("jni/" + path[4:]), f"QNN version mismatch: {path}")
        additions = {}
        for path, expected in EXTRA.items():
            data = vendor.read("jni/" + path[4:])
            check(hashlib.sha256(data).hexdigest() == expected, f"QNN library mismatch: {path}")
            additions[path] = data
        return additions


def strip_archive(source, target, slots, nested, extras=None):
    """Keep compression and ordering, but no old code, signatures or alignment padding."""
    with ZipFile(source) as src, ZipFile(target, "w") as dst:
        names = src.namelist()
        check(len(names) == len(set(names)), "Duplicate ZIP entries")
        check(slots | nested.keys() <= set(names), "Incompatible runtime layout")
        if extras and extras.keys() & set(names):
            check(extras.keys() <= set(names), "Incomplete development QNN runtime")
        for info in src.infolist():
            name = info.filename
            if extras and name in extras:
                check(hashlib.sha256(src.read(info)).hexdigest() == extras[name], f"Invalid {name}")
                continue
            if name.startswith("META-INF/") and name.upper().endswith((".SF", ".RSA", ".DSA", ".EC", ".MF")):
                continue
            item = copy.copy(info)
            item.extra = b""
            if name in slots:
                dst.writestr(item, b"")
            elif name in nested:
                buffer = io.BytesIO()
                strip_archive(io.BytesIO(src.read(info)), buffer, set(nested[name]), {})
                dst.writestr(item, buffer.getvalue())
            else:
                with src.open(info) as reader, dst.open(item, "w") as writer:
                    shutil.copyfileobj(reader, writer, 1024 * 1024)


def bootstrap(args, spec):
    seed = digest(args.apk)
    if args.sha256:
        check(seed == args.sha256.lower(), "Input APK SHA-256 mismatch")
    print("Seed SHA-256", seed)
    # Use the layout and source mappings, never historical release entry digests.
    expected = set(spec["entries"])
    slots = {"classes.dex", "AndroidManifest.xml", "resources.arsc", *spec["assetSources"]}
    slots.update(n for n in expected if n.startswith("res/"))
    with ZipFile(args.apk) as src:
        kernel = hashlib.sha256(src.read(KERNEL)).hexdigest()
    args.base.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.base) as work:
        payload = Path(work) / "payload.zip"
        strip_archive(args.apk, payload, slots, spec["runtimeSources"], EXTRA)
        with ZipFile(payload) as src:
            diff = expected ^ set(src.namelist())
            check(not diff, f"Incompatible JCam APK layout: {sorted(diff)[:4]}")
        receipt = Path(work) / "base.json"
        record = dict(format=1, seedSha256=seed, kernelSha256=kernel, payloadSha256=digest(payload))
        receipt.write_text(json.dumps(record, indent=2) + "\n", encoding="utf8")
        payload.replace(args.base / payload.name)
        receipt.replace(args.base / receipt.name)
        print("Runtime base", args.base, record["payloadSha256"])


def build(args, spec):
    args.runtime_apk = args.base / "payload.zip"
    receipt = args.base / "base.json"
    check(receipt.is_file() and args.runtime_apk.is_file(), "Run build_dev.py bootstrap first")
    record = json.loads(receipt.read_text("utf8"))
    check(record["format"] == 1 and digest(args.runtime_apk) == record["payloadSha256"],
          "Invalid runtime base, bootstrap again from a trusted APK")
    print("Runtime base", args.runtime_apk, record["payloadSha256"])
    if args.native_dir:
        check((args.native_dir / N7).is_file(), "Supply the paired N7 override and n7-pair.json")
        check_native(args.native_dir)
    else:
        check(digest(ROOT / spec["assetSources"][KERNEL]) == record["kernelSha256"],
              "Seed N7 kernel differs from source. Supply a paired --native-dir")
    check(digest(args.apktool) == APKTOOL_SHA, "Expected Apktool 2.11.1")
    check(args.keystore.is_file(), f"Missing local signing key: {args.keystore}")
    check(args.out.resolve() not in {p.resolve() for p in (args.runtime_apk, receipt, args.keystore)},
          "Choose a separate output file")
    args.jdk = find_jdk(args.jdk)
    args.android_jar = find_android(args.android_jar)
    if not args.tools:
        args.tools = args.android_jar.parents[2] / "build-tools/36.0.0"
    args.check_release = False
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.out.parent.resolve()) as tmp:
        tmp = Path(tmp)
        args.manifest = development_manifest(tmp / "AndroidManifest.xml")
        assemble(args, tmp, qnn_additions(args.runtime_apk))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    seed = sub.add_parser("bootstrap", help="strip a trusted, compatible JCam APK into a reusable cache")
    seed.add_argument("apk", type=Path)
    seed.add_argument("--sha256", help="expected digest of the supplied APK")
    dev = sub.add_parser("build", help="compile, align, sign and verify a dev APK")
    for cmd in (seed, dev):
        cmd.add_argument("--base", type=Path, default=BASE)
    for key in ("android-jar", "tools", "jdk", "native-dir"):
        dev.add_argument("--" + key, type=Path)
    dev.add_argument("--apktool", type=Path, default=ROOT / ".cache/tools/apktool_2.11.1.jar")
    dev.add_argument("--deps", type=Path, default=ROOT / ".cache/java")
    dev.add_argument("--keystore", type=Path, default=ROOT / ".cache/signing/jcam-dev.p12")
    dev.add_argument("--out", type=Path, default=ROOT / "build/JCam-dev.apk")
    args = parser.parse_args()
    spec = json.loads((ROOT / "source-manifest.json").read_text("utf8"))
    (bootstrap if args.command == "bootstrap" else build)(args, spec)


if __name__ == "__main__":
    try:
        main()
    except (BadZipFile, OSError, ValueError, KeyError, subprocess.CalledProcessError) as exc:
        sys.exit(f"Development build failed: {exc}")
