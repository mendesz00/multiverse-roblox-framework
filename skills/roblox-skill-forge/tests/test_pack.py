import json
import sys
import tempfile
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"scripts"))
import pack

class PackTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.out=Path(self.tmp.name)/"selection"
    def tearDown(self): self.tmp.cleanup()
    def test_selected(self):
        result=pack.export(self.out,["qa","combat"])
        self.assertEqual(result["selected"],["combat","qa"])
        self.assertEqual(result["files_verified"],4)
        self.assertEqual(pack.verify(self.out),result)
    def test_all(self):
        result=pack.export(self.out,list(pack.forge.FACTORIES))
        self.assertEqual(len(result["selected"]),30)
        self.assertEqual(result["files_verified"],32)
    def test_refuse_overwrite(self):
        pack.export(self.out,["qa"])
        before=(self.out/"manifest.json").read_bytes()
        with self.assertRaises(FileExistsError): pack.export(self.out,["combat"])
        self.assertEqual(before,(self.out/"manifest.json").read_bytes())
    def test_invalid_selection(self):
        for selection in ([],["qa","qa"],["../escape"]):
            with self.assertRaises(ValueError): pack.export(self.out,selection)
        self.assertFalse(self.out.exists())
    def test_tamper(self):
        pack.export(self.out,["qa"])
        (self.out/"skills/roblox-factory-qa/SKILL.md").write_text("modified")
        with self.assertRaises(ValueError): pack.verify(self.out)
    def test_extra(self):
        pack.export(self.out,["qa"])
        (self.out/"extra.txt").write_text("extra")
        with self.assertRaises(ValueError): pack.verify(self.out)
    def test_manifest_path(self):
        pack.export(self.out,["qa"])
        file=self.out/"manifest.json"
        manifest=json.loads(file.read_text())
        manifest["files"]["../outside"]="bad"
        file.write_text(json.dumps(manifest))
        with self.assertRaises(ValueError): pack.verify(self.out)
    def test_symlink(self):
        pack.export(self.out,["qa"])
        file=self.out/"README.md"
        file.unlink()
        external=self.out.parent/"outside"
        external.write_text("private")
        try: file.symlink_to(external)
        except OSError: self.skipTest("symlinks unavailable")
        with self.assertRaises(ValueError): pack.verify(self.out)

if __name__=="__main__": unittest.main(verbosity=2)
