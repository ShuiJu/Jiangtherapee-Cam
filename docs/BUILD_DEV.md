# Build a JCam development APK

The development build uses a local runtime cache. A fresh checkout still needs a trusted, compatible JCam APK once, or a copy of an already prepared cache from a trusted build machine. Git omits model weights, vendor libraries, Python, OpenCV, and other binary dependencies. Keep those files, the extracted cache, and signing keys local.

## Prepare the tools

Run the commands below from the repository root in PowerShell. Use Python 3.11+, a JDK supported by the Android tools (17–25), Android SDK Platform 36 and Build Tools 36.0.0. Set `JAVA_HOME` and `ANDROID_HOME` if automatic discovery fails. Install Apktool 2.11.1 at `.cache/tools/apktool_2.11.1.jar`. Its SHA-256 is checked before compilation. The first build can fetch the pinned JARs listed in `third_party/java-dependencies.json` into `.cache/java`.

Use the existing local signing key for in-place upgrades. For a **new** development identity only, create a single-key PKCS12 file and keep the passwords out of command history.

```powershell
New-Item -ItemType Directory -Force .cache/signing | Out-Null
keytool -genkeypair -storetype PKCS12 -keystore .cache/signing/jcam-dev.p12 -alias jcamdev -keyalg RSA -keysize 3072 -validity 10000
```

## Bootstrap once

Use a known-good build from the same JCam packaging layout. A current dev build is suitable. For example, before overwriting a verified local dev APK, run

```powershell
python -B tools/build_dev.py bootstrap build/JCam-dev.apk
```

To use another provided build or release, pass its path instead. Use `--sha256` with a digest obtained independently when available. This example pins only the supplied seed for that one invocation.

```powershell
python -B tools/build_dev.py bootstrap build/JCam-dev.apk --sha256 3064f332a370720360dcb674d008011c6ce7134510a4302a055ddadb9b7a6631
```

Bootstrap replaces `.cache/runtime-base/payload.zip` and `base.json` after validating the ZIP layout. It drops APK signatures and alignment padding. It empties the DEX, manifest, compiled resources, source assets and mapped scripts in nested ZIPs, keeping their entry names, order and compression methods for the packager. The receipt records the seed, payload and N7 kernel digests. The payload digest detects local corruption. It cannot establish trust in the seed or in a cache supplied together with its receipt.

## Rebuild

The Power-Up workspace has paired N7, RAW and Night overrides in `build/native`. Use

```powershell
python -B tools/validate_dev.py --native-dir build/native --d8
python -B tools/build_dev.py build --native-dir build/native
```

For a fresh clone with a compatible dev payload and no local native changes, reuse the seed's native libraries with

```powershell
python -B tools/validate_dev.py --d8
python -B tools/build_dev.py build
```

The second form requires the seed's N7 kernel to match the checkout. It inherits the seed's native features. To include locally rebuilt native changes or use a seed with a different kernel, supply the matching `libJCamN7.so` and its build-time `n7-pair.json` alongside the other desired overrides. The receipt binds the N7 library and `assets/n7v5/kernels.cl` by SHA-256. Keep the receipt from the native build. See [Nano RAW input](NANO_RAW_WINDOWS.md). A separate NDK rebuild still requires its native toolchain and dependency trees. For the OpenCV input to `tools/native_113.py n7`, its `--runtime-apk` argument accepts `.cache/runtime-base/payload.zip`.

The build validates the payload and native pairing, compiles Java, smali and Android resources, refreshes the mapped assets and scripts, aligns the APK for 16 KiB pages, and prompts for the local keystore password. It verifies signing and alignment before replacing `build/JCam-dev.apk`. Use `--keystore` or `--out` to change these paths. Both subcommands accept `--base` for another private cache directory.

The development build fetches `com.qualcomm.qti:qnn-runtime:2.52.0` from Maven Central on first use. Offline builds can prepopulate `.cache/qnn-2.52.0/qnn-runtime-2.52.0.aar`. [The runtime manifest](../third_party/qnn-runtime.json) pins the archive and the four additional V69/V85 libraries. The builder compares the seed's HTP host, Prepare, System and V73/V75/V79/V81 pairs against that archive, then adds V69/V85 and compresses V73 for install-time extraction. Bootstrap also accepts a development APK containing the complete pinned extension and removes it before checking the original layout.

The source APK is no longer needed after bootstrap. The dev path uses the names and source mappings in `source-manifest.json` without enforcing its historical APK or entry digests. The source and seed must share the expected APK layout and nested script paths. Re-bootstrap when changing runtime dependencies. The historical `tools/build_113.py --check-release` command retains its original pins and comparison behavior.
