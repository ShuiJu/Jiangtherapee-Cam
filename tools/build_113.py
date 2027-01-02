"""Build JCam 11.3 with the public APK as a pinned runtime for models and native dependencies."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import argparse
import copy
import hashlib
import io
import json
import os
import shutil
import subprocess
import struct
import tempfile

from fetch_dependencies import prepare, digest

ROOT = Path(__file__).resolve().parents[1]
CAM = Path("com/prismraw/camera")
RUNTIME_SHA = "21af2d0e9b127c621ba55b81931ef544138d707f6920ed68c7877998fbe797cc"
APKTOOL_SHA = "56d59c524fc764263ba8d345754d8daf55b1887818b15cd3b594f555d249e2db"


def check(value, reason):
    if not value:
        raise ValueError(reason)


def run(*args):
    subprocess.run([str(a) for a in args], check=True)


def resources(args, tmp):
    out = tmp / "resources.apk"
    run(args.tools / "aapt2", "compile", "--dir", ROOT / "app/res", "-o", tmp / "res.zip")
    manifest = Path(getattr(args, "manifest", ROOT / "app/AndroidManifest.xml"))
    if args.check_release:
        # The production overlay kept the 8.6 ordering of the AXML string pool.
        # Use the same version placeholder to reproduce that ordering for comparison.
        xml = manifest.read_text("utf-8")
        check(xml.count('android:versionName="11.3"') == 1, "Wrong release version")
        manifest = tmp / "AndroidManifest.xml"
        manifest.write_text(xml.replace('android:versionName="11.3"', 'android:versionName="8.6.0"'), encoding="utf-8")
    run(args.tools / "aapt2", "link", "-I", args.android_jar, "--manifest",
        manifest, "-o", out, tmp / "res.zip")
    return out


def release_manifest(data):
    xml = bytearray(data)
    kind, header, size, count, styles, flags, start = struct.unpack_from("<HHIIIII", xml, 8)
    check(kind == 1 and flags == 0 and styles == 0, "Expected UTF-16 manifest")
    def entry(value):
        return struct.pack("<H", len(value)) + (value + "\0").encode("utf-16-le")
    old, new = entry("8.6.0"), entry("11.3")
    check(xml.count(old) == 1, "Missing version placeholder")
    pos = xml.index(old) - 8 - start
    offsets = struct.unpack_from(f"<{count}I", xml, 8 + header)
    check(pos in offsets, "Invalid string index")
    for i, offset in enumerate(offsets):
        if offset > pos:
            struct.pack_into("<I", xml, 8 + header + i * 4, offset - 2)
    xml[8+start:8+size] = xml[8+start:8+size].replace(old, new) + b"\0\0"
    return bytes(xml)


def dex(args, tmp, res, original):
    java = [args.jdk / "java", "-Djava.io.tmpdir=" + str(tmp), "-Xmx512m", "-XX:ActiveProcessorCount=4"]
    tool = [*java, "-jar", args.apktool]
    classes = tmp / "classes"
    classes.mkdir()
    src = sorted((ROOT / "app/src").rglob("*.java"))
    deps = sorted(prepare(args.deps))
    sources = tmp / "java.txt"
    sources.write_text("".join('"' + f.as_posix() + '"\n' for f in src + [ROOT / "app/abi/CameraApi.java"]), encoding="utf-8")
    run(args.jdk / "javac", "-J-Djava.io.tmpdir=" + str(tmp), "-encoding", "UTF-8", "-source", "8",
        "-target", "8", "-cp", os.pathsep.join(map(str, [args.android_jar, *deps])),
        "-d", classes, "@" + str(sources))
    handwritten = ROOT / "app/smali"
    groups = {p.stem.split("$")[0] for p in (handwritten / CAM).glob("*.smali")}
    check(not groups.intersection(p.stem for p in src), "Conflicting Java and smali sources")
    # Stubs exist only for javac. D8 reads them as classpath references.
    with ZipFile(tmp / "compiled.jar", "w") as jar, ZipFile(tmp / "stubs.jar", "w") as stubs:
        for p in sorted(classes.rglob("*.class")):
            fn = p.relative_to(classes)
            is_stub = fn.parent == CAM and p.stem.split("$")[0] in groups
            (stubs if is_stub else jar).write(p, fn.as_posix())
    run(*java, "-cp", args.tools / "lib/d8.jar", "com.android.tools.r8.D8",
        "--min-api", "29", "--lib", args.android_jar, "--classpath", tmp / "stubs.jar",
        "--output", tmp / "java.jar", tmp / "compiled.jar", *deps)
    with ZipFile(tmp / "java.jar") as jar, ZipFile(res) as resources_apk, ZipFile(tmp / "java.apk", "w") as apk:
        for name in ["AndroidManifest.xml", "resources.arsc"]:
            apk.writestr(name, resources_apk.read(name))
        apk.writestr("classes.dex", jar.read("classes.dex"))
    project = tmp / "project"
    run(*tool, "d", "-r", "--no-assets", "-p", tmp / "framework", "-o", project, tmp / "java.apk")
    # Apply the source-level release overlays after D8, including the two
    # explicit brightness resets and Night's three progress callbacks.
    from release_overlays import apply
    apply(project / "smali" / CAM)
    for path in sorted(handwritten.rglob("*.smali")):
        target = project / "smali" / path.relative_to(handwritten)
        check(not target.exists(), f"Duplicate dex type {target.name}")
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
    run(*tool, "b", "-f", "-p", tmp / "framework", "-o", tmp / "dex.apk", project)
    with ZipFile(tmp / "dex.apk") as package:
        result = package.read("classes.dex")
    print("Compiled", len(src), "Java files and", len(list(handwritten.rglob("*.smali"))), "smali files")
    print("DEX SHA-256", hashlib.sha256(result).hexdigest())
    if args.check_release:
        check(hashlib.sha256(result).hexdigest() == original, "DEX differs from release")
    return result


def update_archive(source, mapping, verify):
    buffer = io.BytesIO()
    with ZipFile(io.BytesIO(source)) as original, ZipFile(buffer, "w") as dest:
        check(mapping.keys() <= set(original.namelist()), "Unknown script path")
        for item in original.infolist():
            name = item.filename
            if name in mapping:
                data = (ROOT / mapping[name]).read_bytes()
                if name.endswith(".py"):
                    compile(data, name, "exec")
                if verify:
                    check(data == original.read(item), f"Unexpected script change: {name}")
                dest.writestr(copy.copy(item), data)
            else:
                with original.open(item) as src, dest.open(copy.copy(item), "w") as dst:
                    shutil.copyfileobj(src, dst, 1024 * 1024)
    return buffer.getvalue()


def assemble(args, tmp, qnn_additions=None):
    spec = json.loads((ROOT / "source-manifest.json").read_text("utf8"))
    res = resources(args, tmp)
    patches = {"classes.dex": dex(args, tmp, res, spec["dexSha256"])}
    with ZipFile(res) as compiled:
        for name in compiled.namelist():
            patches[name] = compiled.read(name)
    if args.check_release:
        patches["AndroidManifest.xml"] = release_manifest(patches["AndroidManifest.xml"])
    with ZipFile(args.runtime_apk) as runtime, ZipFile(tmp / "unsigned.apk", "w") as out:
        for remote, path in spec["assetSources"].items():
            data = (ROOT / path).read_bytes()
            if args.check_release:
                check(runtime.read(remote) == data, f"Unexpected asset change: {remote}")
            patches[remote] = data
        if args.native_dir:
            check(args.native_dir.is_dir(), "Missing --native-dir")
            for lib in args.native_dir.glob("*.so"):
                dest = "lib/arm64-v8a/" + lib.name
                check(dest in spec["nativeOverrides"], f"Unknown library: {lib.name}")
                patches[dest] = lib.read_bytes()
        check(patches.keys() <= set(runtime.namelist()), "Invalid APK overlay")
        if qnn_additions:
            check(not args.check_release and qnn_additions.keys().isdisjoint(runtime.namelist()),
                  "Invalid development QNN additions")
            check('android:extractNativeLibs="true"' in (ROOT / "app/AndroidManifest.xml").read_text("utf8"),
                  "Compressed QNN libraries require APK extraction")
        for item in runtime.infolist():
            name = item.filename
            # These bundled SM8850 contexts target QNN 2.41, never the dev runtime.
            if not args.check_release and name.startswith(("assets/n7-nezha/", "assets/nezha112/")):
                continue
            if name in spec["runtimeSources"]:
                out.writestr(copy.copy(item), update_archive(runtime.read(item), spec["runtimeSources"][name], args.check_release))
            elif name in patches:
                out.writestr(copy.copy(item), patches[name])
            else:
                target = copy.copy(item)
                if qnn_additions and name in ("lib/arm64-v8a/libQnnHtpV73Stub.so", "lib/arm64-v8a/libQnnHtpV73Skel.so"):
                    target.compress_type = ZIP_DEFLATED
                with runtime.open(item) as src, out.open(target, "w") as dst:
                    shutil.copyfileobj(src, dst, 1024 * 1024)
        for name, data in (qnn_additions or {}).items():
            out.writestr(ZipInfo(name), data, compress_type=ZIP_DEFLATED)
    staged = tmp / "aligned.apk"
    run(args.tools / "zipalign", "-P", "16", "4", tmp / "unsigned.apk", staged)
    if args.keystore:
        run(args.jdk / "java", "-Djava.io.tmpdir=" + str(tmp), "-jar", args.tools / "lib/apksigner.jar",
            "sign", "--ks", args.keystore, "--v4-signing-enabled", "false", staged)
        run(args.jdk / "java", "-jar", args.tools / "lib/apksigner.jar", "verify", staged)
    run(args.tools / "zipalign", "-c", "-P", "16", "4", staged)
    if args.check_release:
        with ZipFile(args.runtime_apk) as ref, ZipFile(staged) as generated:
            check(set(ref.namelist()) == set(generated.namelist()), "Unexpected APK contents")
            for name in ref.namelist():
                if name in spec["runtimeSources"]:
                    with ZipFile(io.BytesIO(ref.read(name))) as a, ZipFile(io.BytesIO(generated.read(name))) as b:
                        check(a.namelist() == b.namelist(), name)
                        for fn in a.namelist():
                            check(a.read(fn) == b.read(fn), fn)
                else:
                    check(ref.read(name) == generated.read(name), f"Release entry differs: {name}")
        print("PASS: DEX, manifest, resources, libraries, models, scripts and nested entries")
    staged.replace(args.out)
    print(args.out, digest(args.out))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ["runtime-apk", "android-jar", "tools", "jdk", "apktool"]:
        parser.add_argument("--" + key, type=Path, required=True)
    parser.add_argument("--deps", type=Path, default=ROOT / ".cache/java")
    parser.add_argument("--native-dir", type=Path)
    parser.add_argument("--keystore", type=Path)
    parser.add_argument("--out", type=Path, default=ROOT / "build/JCam-11.3-local.apk")
    parser.add_argument("--check-release", action="store_true")
    args = parser.parse_args()
    check(args.runtime_apk.resolve() != args.out.resolve(), "Choose a separate output file")
    check(digest(args.runtime_apk) == RUNTIME_SHA, "Expected JCam 11.3 code 83 (Night 601750)")
    check(digest(args.apktool) == APKTOOL_SHA, "Expected Apktool 2.11.1")
    args.out.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=args.out.parent.resolve()) as tmp:
        assemble(args, Path(tmp))
