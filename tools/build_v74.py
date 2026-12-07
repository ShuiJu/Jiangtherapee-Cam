"""Build JCam V7.4 over the signed V7.3 runtime, with an optional local RAWNR backend."""

import argparse
from hashlib import file_digest
from io import BytesIO
import os
from pathlib import Path
from shutil import copyfileobj
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile


BASE_SHA = "2ab5ff562286b7c50a1cb9812960c06dd09dbee5d204dbd324e989287aad261a"
SIGNER_SHA = "bb4fd5de8ce97506e045052c821629bddba42494321c75ed69f3b383994b3f9f"
WRAPPER_SHA = "8d473bf9e9ed0cb8e32f6d2e07a388f6f40aeb6877bee4316683dce2aadefdae"
CPU_SHA = "f2a9fa4866b4d7bafc74eb7429d9432492cd8634eab2d3b9f43a8f8db9b6d2e1"
RAWNR_LIBRARIES = (
    "libbase.so", "libc++.so", "libdmabufheap.so", "libdmabufheap_wrapper.so",
    "libion.so", "libminizip.so", "libvivolog.so", "libvivo.mempool.controller.so",
    "libvivo.mempool.so", "libvivo.vaf.algobase.so", "libvivo.vas.dependency.cutils.so",
    "libvivo.vas.dependency.ui.so", "libvivo.vas.file.ops.so", "libvivo.vas.dependency.so",
    "libvivo_platform_common.so", "libvivo.vaf.utils.so", "libvivo.camera3rd.log.so",
    "libvdnn.so", "libvivo_raw_nr.so", "libvivo_raw_nr_cpu.so",
)
RUNTIME = "assets/jsr-sf-runtime.zip"
RUNTIME_CHANGES = ("dng.py", "vivo_hdr_export.py", "n7_align.py", "neif_aligned.py", "NEIF-LICENSE.txt")
ARM64 = "lib/arm64-v8a/"
N7_PRIORS = ("prior.tflite", "prior-compatible.tflite")
RAWNR_PRIVATE_LIBS = "assets/rawnr-private-libs.txt"


def sha256(path):
    with path.open("rb") as stream:
        return file_digest(stream, "sha256").hexdigest()


def copy_entry(source, target, entry):
    with source.open(entry) as data, target.open(entry, "w") as out:
        copyfileobj(data, out, 1 << 20)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("base", "out", "build-tools", "android-jar", "jdk", "java-deps", "signing-key"):
        parser.add_argument("--" + name, type=lambda value: Path(value).resolve(), required=True)
    parser.add_argument("--rawnr-lib", type=lambda value: Path(value).resolve(), action="append", default=[])
    parser.add_argument("--ndk-clang", type=lambda value: Path(value).resolve())
    parser.add_argument("--n7-priors", type=Path, required=True,
                        help="Directory with the HTP and LiteRT N7 Prior exports")
    args = parser.parse_args()
    libs = {path.name: path for path in args.rawnr_lib}
    if libs and (set(libs) != set(RAWNR_LIBRARIES) or len(libs) != len(args.rawnr_lib) or not args.ndk_clang):
        parser.error("Night requires the full local RAWNR library set and --ndk-clang")
    if sha256(args.base) != BASE_SHA:
        raise ValueError("Expected the verified JCam V7.3 runtime APK")
    for name, digest in (("libvivo_raw_nr.so", WRAPPER_SHA), ("libvivo_raw_nr_cpu.so", CPU_SHA)):
        if libs and sha256(libs[name]) != digest:
            raise ValueError(f"Unexpected PD2547MA binary: {name}")
    if not os.environ.get("JCAM_SIGN_PASSWORD"):
        parser.error("Set JCAM_SIGN_PASSWORD to the V7.3 signing password")
    priors = {"assets/n7v5/" + name: args.n7_priors.resolve() / name for name in N7_PRIORS}
    for path in priors.values():
        with path.open("rb") as model:
            if model.read(8)[4:] != b"TFL3":
                raise ValueError(f"Invalid N7 Prior asset: {path}")
    root = Path(__file__).resolve().parents[1]
    deps = sorted(args.java_deps.glob("*.jar"))
    tools, jdk = args.build_tools, args.jdk
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="v74-build-", dir=args.out.parent) as temporary:
        work = Path(temporary)
        env = dict(os.environ, TEMP=temporary, TMP=temporary, TMPDIR=temporary)
        java = [jdk / "java.exe", "-XX:ActiveProcessorCount=6", "-Djava.io.tmpdir=" + temporary]

        def run(*command, **options):
            return subprocess.run([str(arg) for arg in command], cwd=root, env=env, check=True, **options)

        classes, dex = work / "classes", work / "dex"
        classes.mkdir()
        dex.mkdir()
        sources = work / "javac-sources.txt"
        sources.write_text("".join(f'"{path.as_posix()}"\n' for path in sorted((root / "app/src").rglob("*.java"))),
                           encoding="utf-8")
        run(jdk / "javac.exe", "-J-Djava.io.tmpdir=" + temporary, "-encoding", "UTF-8",
            "-source", "8", "-target", "8", "-cp", os.pathsep.join(map(str, [args.android_jar, *deps])),
            "-d", classes, "@" + str(sources))
        jar = work / "classes.jar"
        run(jdk / "jar.exe", "cf", jar, "-C", classes, ".")
        run(*java, "-cp", tools / "lib/d8.jar", "com.android.tools.r8.D8", "--lib", args.android_jar,
            "--min-api", "29", "--output", dex, jar, *deps)
        resources, unsigned = work / "res.zip", work / "unsigned.apk"
        run(tools / "aapt2.exe", "compile", "--dir", root / "app/res", "-o", resources)
        run(tools / "aapt2.exe", "link", "-I", args.android_jar, "--manifest", root / "app/AndroidManifest.xml",
            "-o", unsigned, resources)
        if libs:
            runner = work / "libJCamRawNrRunner.so"
            run(args.ndk_clang, "--driver-mode=g++", "--target=aarch64-linux-android29", "-std=c++17",
                "-O3", "-static-libstdc++", "-Wl,-z,max-page-size=16384", "-ldl",
                root / "native/vivo_superraw/rawnr_runner.cpp", "-o", runner)
            libs[runner.name] = runner
        with ZipFile(args.base) as base, ZipFile(unsigned, "a", ZIP_DEFLATED) as apk:
            if any(ARM64 + name in base.namelist() for name in libs):
                raise ValueError("RAWNR runtime overlaps the V7.3 native runtime")
            for entry in base.infolist():
                if entry.filename in priors:
                    apk.write(priors[entry.filename], entry.filename, ZIP_STORED)
                elif not entry.is_dir() and entry.filename.startswith(("lib/", "assets/")) and entry.filename != RUNTIME:
                    copy_entry(base, apk, entry)
            asset = work / "jsr-sf-runtime.zip"
            with ZipFile(BytesIO(base.read(RUNTIME))) as old, ZipFile(asset, "w", ZIP_DEFLATED) as new:
                for entry in old.infolist():
                    if entry.filename not in RUNTIME_CHANGES:
                        copy_entry(old, new, entry)
                for name in RUNTIME_CHANGES:
                    new.write(root / "mobile-jsr-sf" / name, name)
            apk.write(asset, RUNTIME, ZIP_STORED)
            for path in sorted(dex.glob("*.dex")):
                apk.write(path, path.name)
            for name, path in libs.items():
                apk.write(path, ARM64 + name, ZIP_STORED)
            if libs:
                apk.writestr(RAWNR_PRIVATE_LIBS, "\n".join(sorted(libs)) + "\n")
        aligned, signed = work / "aligned.apk", work / "signed.apk"
        run(tools / "zipalign.exe", "-P", "16", "4", unsigned, aligned)
        signer = [*java, "-jar", tools / "lib/apksigner.jar"]
        run(*signer, "sign", "--ks", args.signing_key, "--ks-key-alias", "development",
            "--ks-pass", "env:JCAM_SIGN_PASSWORD", "--key-pass", "env:JCAM_SIGN_PASSWORD",
            "--v1-signing-enabled", "false", "--out", signed, aligned)
        cert = run(*signer, "verify", "--print-certs", signed, capture_output=True, text=True).stdout
        if SIGNER_SHA not in cert.lower():
            raise ValueError("The signing certificate differs from V7.3")
        run(tools / "zipalign.exe", "-c", "-P", "16", "4", signed)
        with ZipFile(signed) as apk:
            if len(apk.namelist()) != len(set(apk.namelist())) or apk.testzip() is not None:
                raise ValueError("Invalid signed APK entries")
        signed.replace(args.out)
    print(f"{args.out} {args.out.stat().st_size} bytes SHA-256 {sha256(args.out)}", flush=True)


if __name__ == "__main__":
    main()
