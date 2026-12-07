"""Build JCam over a verified R6 Android runtime APK."""

import argparse
import hashlib
from io import BytesIO
import os
from pathlib import Path
import shutil
import subprocess
from xml.etree import ElementTree
import zipfile

from build_vivo_aihdr import build_vivo_aihdr


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("base", "out", "sdk", "jdk", "java-deps", "signing-key"):
        parser.add_argument("--" + name, type=Path, required=True)
    parser.add_argument("--ndk-clang", type=Path, required=True, help="Android NDK host clang executable")
    parser.add_argument("--turbojpeg-source", type=Path, required=True, help="libjpeg-turbo source directory")
    parser.add_argument("--turbojpeg-lib", type=Path, required=True, help="Android arm64 libturbojpeg.a")
    parser.add_argument("--qnn-runtime", type=Path, help="Supply device libraries for bases without QNN V73")
    parser.add_argument("--litert-sdk", type=Path, required=True,
                        help="LiteRT 2.4.1 headers under include/ and arm64 libraries under jni/arm64-v8a/")
    vivo_inputs = ("vivo-clang", "vivo-opencv", "vivo-assets", "vivo-calibration")
    for name in vivo_inputs:
        parser.add_argument("--" + name, type=Path)
    args = parser.parse_args()
    vivo_paths = [getattr(args, name.replace("-", "_")) for name in vivo_inputs]
    if any(vivo_paths) and not all(vivo_paths):
        parser.error("Provide all four --vivo-* arguments to rebuild AIHDR and SuperRAW")
    root = Path(__file__).resolve().parents[1]
    output = args.out.resolve()
    output.mkdir(parents=True, exist_ok=True)
    tmp = output / "tmp"
    tmp.mkdir(exist_ok=True)
    env = dict(os.environ, TEMP=str(tmp), TMP=str(tmp), TMPDIR=str(tmp))
    tools = args.sdk / "android-15"
    android = args.sdk / "android-35/android.jar"
    java = [args.jdk / "java.exe", "-XX:ActiveProcessorCount=6", "-Djava.io.tmpdir=" + str(tmp)]

    def run(*command):
        subprocess.run([str(arg) for arg in command], cwd=root, env=env, check=True)

    with args.base.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    if digest not in {
        "4b3771483ecf69b54f20440017ced28878876841db1f36bed8b235c5003d6d66",
        "4ae325e26c74160ec138b85a388e0570a34524a21d066bade284726273afd4cb",
        "f6762be364e83a30cbc4a0d7c53ee2b3112c0301efac3ce40748578ae2b635df",
        "f48eeeee774dcb7eade744fa167624ecffbdcc2d9b8a1003d28fdb12476a3de5",
        "2f670a525bf64679b3e17b57b677fc9f5ae37f8d609e03f1fd4b19ab9b69ed3c",
        "9eca8c22aea7a384acca1b3caee97b1730d4a0c786dee76a2caba9d182bf9a9d",
        "8997f37288a0cf499ba4cf53ca946d8cc8a6dcb2680076fe518cf45738dabdd8",
    }:
        raise ValueError(f"Unexpected R6 runtime {digest}")

    vivo_files = {}
    if args.vivo_clang is not None:
        vivo_files = build_vivo_aihdr(run, args.vivo_clang, args.vivo_opencv,
                                     args.vivo_assets, output, args.vivo_calibration)
    darktable_source = root / "native/darktable/auto_exposure.c"
    darktable_meter = output / "libJCamDarktableAE.so"
    run(args.ndk_clang, "--target=aarch64-linux-android29", "-std=c11", "-O3", "-ffp-contract=off",
        "-shared", "-fPIC", "-Wl,-z,max-page-size=16384", darktable_source, "-o", darktable_meter, "-lm")
    diagnostics = output / "libJCamN7Diagnostics.so"
    run(args.ndk_clang, "--target=aarch64-linux-android29", "-std=c++17", "-O2",
        "-shared", "-fPIC", "-Wl,-z,max-page-size=16384", root / "native/n7_diagnostics.cpp",
        "-o", diagnostics, "-lc++", "-ldl", "-lneuralnetworks")
    m9_lut = output / "libJCamM9.so"
    run(args.ndk_clang, "--driver-mode=g++", "--target=aarch64-linux-android29",
        "-std=c++17", "-O3", "-shared", "-fPIC", "-static-libstdc++",
        "-Wl,-z,max-page-size=16384", root / "native/m9_lut.cpp", "-o", m9_lut, "-ljnigraphics")
    jpeg = output / "libJCamJsrJpeg.so"
    run(args.ndk_clang, "--driver-mode=g++", "--target=aarch64-linux-android29",
        "-std=c++17", "-O3", "-shared", "-fPIC", "-static-libstdc++",
        "-Wl,-z,max-page-size=16384", "-Wl,--exclude-libs,ALL", "-I", args.turbojpeg_source / "src",
        root / "native/jsr_sf_jpeg.cpp", args.turbojpeg_lib, "-o", jpeg)
    litert = args.litert_sdk.resolve()
    litert_libraries = litert / "jni/arm64-v8a"
    litert_files = ("libLiteRt.so", "libLiteRtClGlAccelerator.so",
                    "libLiteRtCompilerPlugin_MediaTek.so", "libLiteRtDispatch_MediaTek.so")
    accelerator = output / "libJCamN7LiteRt.so"
    run(args.ndk_clang, "--target=aarch64-linux-android29", "-std=c++17", "-O2",
        "-shared", "-fPIC", "-Wl,-z,max-page-size=16384", "-I", litert / "include",
        root / "native/n7_litert.cpp", "-ldl", "-lc++", "-o", accelerator)
    from port_n7_prior_padding import convert
    prior = output / "prior-compatible.tflite"
    prior.write_bytes(convert((root / "app/assets/n7v5/prior.tflite").read_bytes()))
    classes = output / "classes"
    dex = output / "dex"
    classes.mkdir(exist_ok=True)
    dex.mkdir(exist_ok=True)
    for stale in dex.glob("*.dex"):
        stale.unlink()
    deps = sorted(args.java_deps.glob("*.jar"))
    source_list = tmp / "javac-sources.txt"
    source_list.write_text("".join(f'"{path.as_posix()}"\n' for path in sorted((root / "app/src").rglob("*.java"))),
                           encoding="utf8")
    run(args.jdk / "javac.exe", "-J-Djava.io.tmpdir=" + str(tmp), "-encoding", "UTF-8",
        "-source", "8", "-target", "8", "-cp", os.pathsep.join(map(str, [android, *deps])),
        "-d", classes, "@" + str(source_list))
    jar = output / "classes.jar"
    run(args.jdk / "jar.exe", "cf", jar, "-C", classes, ".")
    run(*java, "-cp", tools / "lib/d8.jar", "com.android.tools.r8.D8", "--lib", android,
        "--min-api", "29", "--output", dex, jar, *deps)
    resources = output / "camera-res.zip"
    run(tools / "aapt2.exe", "compile", "--dir", root / "app/res", "-o", resources)
    unaligned = output / "camera-unaligned.apk"
    run(tools / "aapt2.exe", "link", "-I", android, "--manifest", root / "app/AndroidManifest.xml",
        "-o", unaligned, resources)

    entries = {
        **{"lib/arm64-v8a/" + name: output / name for name in ("libprism.so", "libJCamN7.so")},
        "lib/arm64-v8a/libJCamDarktableAE.so": darktable_meter,
        "lib/arm64-v8a/libJCamN7Diagnostics.so": diagnostics,
        "lib/arm64-v8a/libJCamM9.so": m9_lut,
        "lib/arm64-v8a/libJCamJsrJpeg.so": jpeg,
        "assets/third-party/libjpeg-turbo-LICENSE.md": args.turbojpeg_source / "LICENSE.md",
        "lib/arm64-v8a/libJCamN7LiteRt.so": accelerator,
        **{"lib/arm64-v8a/" + name: litert_libraries / name for name in litert_files},
        "assets/third-party/litert/LICENSE": litert / "LICENSE",
        "assets/third-party/darktable/auto_exposure.c": darktable_source,
        "assets/third-party/darktable/COPYING": root / "LICENSE",
        **{"assets/n7v5/" + name: root / "app/assets/n7v5" / name
           for name in ("kernels.cl", "prior.tflite", "frame.tflite")},
        "assets/n7v5/prior-compatible.tflite": prior,
        "assets/jsr-sf-runtime.zip": output / "jsr-sf-runtime.zip",
        "assets/jtl-runtime.zip": output / "jtl-runtime.zip",
        "assets/m9-runtime.zip": output / "m9-runtime.zip",
        **vivo_files,
    }
    qnn_device_libraries = ("libQnnHtpV73Stub.so", "libQnnHtpV73Skel.so")
    with zipfile.ZipFile(args.base) as original, zipfile.ZipFile(unaligned, "a", zipfile.ZIP_DEFLATED) as target:
        runtime_sources = {
            "assets/jsr-sf-runtime.zip": ("mobile-jsr-sf", ("run.py", "dng.py", "n7_align.py", "n7_dng.py",
                                                          "neif_aligned.py", "NEIF-LICENSE.txt", "vivo_hdr_export.py")),
            "assets/jtl-runtime.zip": ("mobile-jtl", ("jtl/engine.py", "jtl/linear_dng.py", "jtl/lossless_jpeg.py", "jtl/mobile.py", "jtl/raw_core.py", "jtl/sensor.py", "jtl/fast_preview.py")),
            "assets/m9-runtime.zip": ("m9", ("m9_mobile.py", "m9/dcp.py")),
        }
        for asset, (directory, sources) in runtime_sources.items():
            with zipfile.ZipFile(BytesIO(original.read(asset))) as previous, \
                    zipfile.ZipFile(entries[asset], "w", zipfile.ZIP_DEFLATED) as runtime:
                for item in previous.infolist():
                    if item.filename not in sources:
                        with previous.open(item) as source, runtime.open(item, "w") as destination:
                            shutil.copyfileobj(source, destination, 1 << 20)
                for name in sources:
                    runtime.write(root / directory / name, name)
        if args.qnn_runtime:
            with zipfile.ZipFile(args.qnn_runtime) as qnn:
                for name in ("libQnnHtp.so", "libQnnHtpPrepare.so", "libQnnSystem.so"):
                    if qnn.read("jni/arm64-v8a/" + name) != original.read("lib/arm64-v8a/" + name):
                        raise ValueError(f"QNN dependency differs from the R6 runtime: {name}")
                for name in qnn_device_libraries:
                    target.writestr("lib/arm64-v8a/" + name, qnn.read("jni/arm64-v8a/" + name),
                                    zipfile.ZIP_STORED)
        else:
            for name in qnn_device_libraries:
                original.getinfo("lib/arm64-v8a/" + name)
        qnn_replacements = {"lib/arm64-v8a/" + name for name in qnn_device_libraries} if args.qnn_runtime else set()
        for item in original.infolist():
            if (item.is_dir() or item.filename in entries or item.filename in qnn_replacements
                    or not item.filename.startswith(("assets/", "lib/"))):
                continue
            if item.filename.startswith("assets/cloud/") or item.filename.endswith("/libjcam_clouddng.so"):
                continue
            with original.open(item) as source, target.open(item, "w") as destination:
                shutil.copyfileobj(source, destination, 1 << 20)
        for path in sorted(dex.glob("*.dex")):
            target.write(path, path.name)
        for name, path in entries.items():
            target.write(path, name, compress_type=zipfile.ZIP_STORED)

    aligned = output / "camera-aligned.apk"
    version = ElementTree.parse(root / "app/AndroidManifest.xml").getroot().attrib[
        "{http://schemas.android.com/apk/res/android}versionName"]
    signed = output / f"JCAMR{version}.apk"
    run(tools / "zipalign.exe", "-f", "-P", "16", "4", unaligned, aligned)
    signer = [*java, "-Xmx128m", "-jar", tools / "lib/apksigner.jar"]
    run(*signer, "sign", "--ks", args.signing_key, "--ks-key-alias", "development",
        "--ks-pass", "env:JCAM_SIGN_PASSWORD", "--key-pass", "env:JCAM_SIGN_PASSWORD",
        "--v1-signing-enabled", "false",
        "--out", signed, aligned)
    run(*signer, "verify", "--print-certs", signed)
    run(tools / "zipalign.exe", "-c", "-P", "16", "4", signed)
    with zipfile.ZipFile(signed) as package:
        assert len(package.namelist()) == len(set(package.namelist()))
        assert package.testzip() is None
        assert all(package.getinfo(name).compress_type == zipfile.ZIP_STORED for name in entries)
        for name, path in vivo_files.items():
            with package.open(name) as packaged, path.open("rb") as built:
                assert hashlib.file_digest(packaged, "sha256").digest() == hashlib.file_digest(built, "sha256").digest(), name
        for asset, (directory, sources) in runtime_sources.items():
            with zipfile.ZipFile(BytesIO(package.read(asset))) as runtime:
                for name in sources:
                    assert runtime.read(name) == (root / directory / name).read_bytes(), name
    with signed.open("rb") as stream:
        print(signed, signed.stat().st_size, hashlib.file_digest(stream, "sha256").hexdigest(), flush=True)
    aligned.unlink()
    unaligned.unlink()


if __name__ == "__main__":
    main()
