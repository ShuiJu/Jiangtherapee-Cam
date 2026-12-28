"""Host validation only. Run python tools/validate_dev.py [--d8] from any directory.

For a rebuilt N7 library, --native-dir expects n7-pair.json written at native
build time. Keys are libJCamN7.so and assets/n7v5/kernels.cl, values are SHA-256
hex digests of the paired artifacts. Never regenerate this receipt at validation.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile

from fetch_dependencies import digest, prepare

ROOT = Path(__file__).resolve().parents[1]
CAM = "com/prismraw/camera"
ABI = ROOT / "app/abi/CameraApi.java"
SMALI = ROOT / "app/smali"
# javap output is parsed below. JDK 17 can default to the Windows system code page.
TOOL_LOCALE = ["-J-Duser.language=en", "-J-Dfile.encoding=UTF-8"]


def check(condition, message):
    if not condition:
        raise ValueError(message)


def find_jdk(explicit):
    candidates = []
    if explicit:
        candidates.append(explicit)
    else:
        if os.getenv("JAVA_HOME"):
            candidates.append(Path(os.environ["JAVA_HOME"]))
        if shutil.which("javac"):
            candidates.append(Path(shutil.which("javac")).resolve().parent)
        programs = Path(os.getenv("ProgramFiles", "C:/Program Files"))
        for base in [programs / "Java", programs / "Eclipse Adoptium", Path.home() / ".jdks",
                     Path("/usr/lib/jvm"), Path("/Library/Java/JavaVirtualMachines")]:
            candidates.extend(sorted(base.glob("*"), reverse=True))
    ext = ".exe" if os.name == "nt" else ""
    for candidate in candidates:
        for folder in (candidate / "bin", candidate, candidate / "Contents/Home/bin"):
            if all((folder / (tool + ext)).is_file() for tool in ("java", "javac", "javap")):
                version = subprocess.check_output([folder / "javac", "-version"], text=True,
                                                  stderr=subprocess.STDOUT)
                match = re.search(r"javac (\d+)", version)
                if match and 17 <= int(match[1]) <= 25:
                    print(match[0], folder, flush=True)
                    return folder
    raise ValueError("Set JAVA_HOME or --jdk to a JDK 17–25 installation or its bin directory")


def find_android(explicit):
    if explicit:
        check(explicit.is_file(), f"Missing {explicit}")
        return explicit.resolve()
    roots = [Path(os.environ[k]) for k in ("ANDROID_HOME", "ANDROID_SDK_ROOT") if os.getenv(k)]
    roots += [Path(os.getenv("LOCALAPPDATA", Path.home())) / "Android/Sdk",
              Path.home() / "Android/Sdk", Path.home() / "Library/Android/sdk"]
    for sdk in roots:
        jars = [p for p in sdk.glob("platforms/android-*/android.jar")
                if p.parent.name[8:].isdigit()]
        if jars:
            return max(jars, key=lambda p: int(p.parent.name[8:])).resolve()
    raise ValueError("Set ANDROID_HOME or --android-jar to locate the Android SDK")


def check_native(directory):
    spec = json.loads((ROOT / "source-manifest.json").read_text("utf8"))
    check(directory.is_dir(), f"Missing native directory {directory}")
    libraries = {p.name for p in directory.glob("*.so")}
    check(libraries, f"No .so files in {directory}")
    for lib in libraries:
        check("lib/arm64-v8a/" + lib in spec["nativeOverrides"], f"Unknown native override {lib}")
    kernel = "assets/n7v5/kernels.cl"
    sha = digest(ROOT / spec["assetSources"][kernel])
    n7 = "libJCamN7.so"
    if n7 in libraries:
        receipt = json.loads((directory / "n7-pair.json").read_text("utf8"))
        check(receipt.get(n7) == digest(directory / n7) and receipt.get(kernel) == sha,
              "N7 library/kernel pair differs from the native build receipt")
    else:
        check(sha == spec["entries"][kernel], "Modified N7 kernel requires a paired libJCamN7.so")
    print(f"Native overrides verified: {len(libraries)}")


def check_stub(name, declaration, body, smali):
    # javap provides erased JVM descriptors, including nested types and arrays.
    # Ignore implicit no-arg constructors in compile-only placeholders.
    lines = smali.read_text("utf8").splitlines()
    kind = "interface" if "interface " in declaration else "class"
    check(("interface" in lines[0].split()) == (kind == "interface"), f"ABI kind mismatch: {name}")
    for relation, parent in re.findall(r"\b(extends|implements) ([\w.$]+)", declaration):
        directive = ".super" if relation == "extends" and kind == "class" else ".implements"
        check(f"{directive} L{parent.replace('.', '/')};" in lines, f"ABI {relation} mismatch: {name}")
    members = {}
    for line in lines:
        if line.startswith((".method ", ".field ")):
            signature, _, value = line.partition(" = ")
            *flags, member = signature.split()
            members[member] = (flags, value)
    count = 0
    for header, desc in re.findall(r"^  (\S[^\n]*)\n    descriptor: (\S+)", body, re.M):
        prefix, _, value = header.rstrip(";").partition(" = ")
        *flags, member = prefix.partition("(")[0].split()
        if member.replace(".", "/") == name:
            if desc == "()V":
                continue
            member = "<init>"
        signature = member + ("" if desc.startswith("(") else ":") + desc
        target = f"{name}:{signature}"
        check(signature in members, f"Missing smali ABI member {target}")
        actual, literal = members[signature]
        check(("static" in flags) == ("static" in actual) and "private" not in actual
              and ("public" not in flags or "public" in actual), f"ABI access mismatch: {target}")
        if value and desc == "I":
            check(literal and int(value, 0) == int(literal, 0), f"Inlined ABI constant mismatch: {target}")
        count += 1
    return count


def check_abi(jdk, classes, sources):
    owners = {}
    for path in SMALI.rglob("*.smali"):
        with path.open(encoding="utf8") as stream:
            owner = next((line.split()[-1][1:-1] for line in stream if line.startswith(".class ")), None)
        check(owner, f"Missing smali class declaration in {path}")
        check(owner not in owners, f"Duplicate smali declaration {owner}")
        check(owner == path.relative_to(SMALI).with_suffix("").as_posix(), f"Wrong smali path {path}")
        owners[owner] = path
    groups = {name.partition("$")[0] for name in owners if name.rpartition("/")[0] == CAM}
    # Mirror build_113.dex's filename guard as well as checking actual binary names.
    for source in sources:
        check(f"{CAM}/{source.stem}" not in groups, f"Java/smali source conflict: {source}")
    stubs = set()
    checked = 0
    binaries = sorted(p.relative_to(classes).with_suffix("").as_posix() for p in classes.rglob("*.class"))
    for start in range(0, len(binaries), 100):
        batch = binaries[start:start + 100]
        output = subprocess.check_output([jdk / "javap", *TOOL_LOCALE, "-s", "-p",
                                          "-constants", "-classpath", classes,
                                          *(n.replace("/", ".") for n in batch)], text=True, encoding="utf8")
        blocks = re.findall(r'^Compiled from "([^"]+)"\n([^\n]*)\n(.*?)^}', output, re.M | re.S)
        check(len(blocks) == len(batch), "Cannot read javap class origins")
        for name, (source, declaration, body) in zip(batch, blocks):
            if source == ABI.name:
                check(name in owners and name.partition("$")[0] in groups, f"Orphan ABI stub {name}")
                checked += check_stub(name, declaration, body, owners[name])
                stubs.add(name)
            else:
                check(name not in owners and name.partition("$")[0] not in groups,
                      f"Java/smali binary conflict: {source} -> {name}")
    check(stubs and checked, "No ABI declarations checked")
    print(f"ABI OK: {len(owners)} smali types, {len(stubs)} stub types, {checked} members")
    return stubs


def run_d8(jdk, android, deps, classes, stubs, tmp):
    tools = android.parents[2] / "build-tools"
    jars = list(tools.glob("*/lib/d8.jar"))
    check(jars, f"No D8 in {tools}")
    d8 = max(jars, key=lambda p: tuple(map(int, re.findall(r"\d+", p.parents[1].name))))
    with ZipFile(tmp / "java.jar", "w") as app, ZipFile(tmp / "abi.jar", "w") as abi:
        for path in classes.rglob("*.class"):
            name = path.relative_to(classes).as_posix()
            (abi if name[:-6] in stubs else app).write(path, name)
    subprocess.run([jdk / "java", "-cp", d8, "com.android.tools.r8.D8", "--min-api", "29",
                    "--lib", android, "--classpath", tmp / "abi.jar", "--output", tmp / "dex.zip",
                    tmp / "java.jar", *deps], check=True)
    with ZipFile(tmp / "dex.zip") as result:
        check(result.namelist() == ["classes.dex"], "Release overlay expects a single classes.dex")
    print("D8 OK: Java + dependencies, stubs excluded")


def run_tests(jdk, classes, tmp):
    root = ROOT / "tests/com"
    sources = sorted(root.rglob("*.java"))
    tests = [p for p in sources if p.name.endswith("Test.java")]
    check(tests, "No standalone JVM tests found")
    out = tmp / "tests"
    subprocess.run([jdk / "javac", *TOOL_LOCALE, "--release", "8", "-Xlint:-options", "-encoding", "UTF-8",
                    "-cp", classes, "-d", out, *sources], check=True)
    for test in tests:
        name = ".".join(test.relative_to(root.parent).with_suffix("").parts)
        subprocess.run([jdk / "java", "-ea", "-cp", os.pathsep.join(map(str, (out, classes))), name],
                       check=True)
    print(f"PASS: {len(tests)} JVM test programs")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jdk", type=Path)
    parser.add_argument("--android-jar", type=Path)
    parser.add_argument("--deps", type=Path, default=ROOT / ".cache/java")
    parser.add_argument("--native-dir", type=Path)
    parser.add_argument("--d8", action="store_true", help="Also run the SDK D8 compiler")
    args = parser.parse_args()
    if args.native_dir:
        check_native(args.native_dir)
    jdk = find_jdk(args.jdk)
    android = find_android(args.android_jar)
    print("SDK", android, flush=True)
    deps = sorted(prepare(args.deps))
    sources = sorted((ROOT / "app/src").rglob("*.java"))
    check(not any(p.name == ABI.name for p in sources), "CameraApi.java is reserved for ABI stubs")
    with tempfile.TemporaryDirectory(prefix="jcam-dev-") as work:
        tmp = Path(work)
        classes = tmp / "classes"
        files = tmp / "sources.txt"
        files.write_text("".join(f'"{p.as_posix()}"\n' for p in [*sources, ABI]), "utf8")
        # Match build_113.dex. --release 8 hides Android-supported methods such as Math.fma.
        subprocess.run([jdk / "javac", *TOOL_LOCALE, "-proc:none", "-encoding", "UTF-8", "-Xlint:-options",
                        "-source", "8", "-target", "8", "-d", classes,
                        "-cp", os.pathsep.join(map(str, [android, *deps])), "@" + str(files)], check=True)
        print(f"Compiled {len(sources)} app Java files + {ABI.name}", flush=True)
        stubs = check_abi(jdk, classes, sources)
        if args.d8:
            run_d8(jdk, android, deps, classes, stubs, tmp)
        run_tests(jdk, classes, tmp)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"Validation failed: {error}")
