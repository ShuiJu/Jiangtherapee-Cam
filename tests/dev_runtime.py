"""Exercise the development payload with a small synthetic APK and no SDK."""
import hashlib
import io
import json
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import build_dev as dev


class RuntimeTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.args = SimpleNamespace(base=self.root / "base", apk=self.root / "seed.apk",
                                    sha256=None, native_dir=None)
        self.compiled = {"AndroidManifest.xml", "resources.arsc", "classes.dex", "res/icon.xml"}
        nested = io.BytesIO()
        with ZipFile(nested, "w") as scripts:
            scripts.writestr("worker.py", b"old script")
            scripts.writestr("model.bin", b"model")
        self.archive = "assets/jtl-runtime.zip"
        self.library = "lib/arm64-v8a/libJCamN7.so"
        with ZipFile(self.args.apk, "w") as apk:
            for name in self.compiled | {"META-INF/OLD.SF", "META-INF/OLD.RSA", "META-INF/MANIFEST.MF"}:
                apk.writestr(name, b"old")
            apk.writestr(dev.KERNEL, b"paired kernel")
            apk.writestr(self.library, b"binary")
            apk.writestr(self.archive, nested.getvalue())
        self.spec = dict(entries=dict.fromkeys(self.compiled | {dev.KERNEL, self.library, self.archive}, "stale"),
                         assetSources={dev.KERNEL: self.root / "kernel.cl"},
                         runtimeSources={self.archive: {"worker.py": "worker.py"}})
        self.args.sha256 = dev.digest(self.args.apk)

    def test_strip_reuse_and_integrity(self):
        dev.bootstrap(self.args, self.spec)
        self.args.apk.unlink()
        payload = self.args.base / "payload.zip"
        receipt = json.loads((self.args.base / "base.json").read_text())
        self.assertEqual(receipt["kernelSha256"], hashlib.sha256(b"paired kernel").hexdigest())
        with ZipFile(payload) as apk:
            self.assertEqual(set(apk.namelist()), set(self.spec["entries"]))
            self.assertEqual(apk.read(self.library), b"binary")
            for name in self.compiled | {dev.KERNEL}:
                self.assertEqual(apk.read(name), b"")
            with ZipFile(io.BytesIO(apk.read(self.archive))) as runtime:
                self.assertEqual(runtime.read("worker.py"), b"")
                self.assertEqual(runtime.read("model.bin"), b"model")
        kernel = self.spec["assetSources"][dev.KERNEL]
        kernel.write_bytes(b"other kernel")
        with self.assertRaisesRegex(ValueError, "paired"):
            dev.build(self.args, self.spec)
        kernel.write_bytes(b"paired kernel")
        self.args.keystore = self.args.apktool = self.root / "dummy"
        self.args.keystore.touch()
        self.args.out = self.root / "dev.apk"
        self.args.jdk = self.args.android_jar = self.args.tools = self.root
        with patch.object(dev, "APKTOOL_SHA", dev.digest(self.args.apktool)), \
                patch.object(dev, "find_jdk"), patch.object(dev, "find_android"), \
                patch.object(dev, "assemble") as assemble:
            dev.build(self.args, self.spec)
            assemble.assert_called_once()
            self.assertEqual(self.args.runtime_apk, payload)
            self.assertFalse(self.args.check_release)
        with payload.open("ab") as out:
            out.write(b"changed")
        with self.assertRaisesRegex(ValueError, "Invalid runtime base"):
            dev.build(self.args, self.spec)

    def test_reject_incompatible_seed(self):
        self.spec["entries"]["extra"] = "missing"
        with self.assertRaisesRegex(ValueError, "layout"):
            dev.bootstrap(self.args, self.spec)
        self.assertFalse((self.args.base / "base.json").exists())
        self.args.sha256 = "0" * 64
        with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
            dev.bootstrap(self.args, self.spec)


if __name__ == "__main__":
    unittest.main(verbosity=2)
