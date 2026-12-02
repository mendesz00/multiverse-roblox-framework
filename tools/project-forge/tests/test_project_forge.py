import json
import sys
import tempfile
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import project_forge as f

class ProjectTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.base=Path(self.tmp.name)
    def tearDown(self): self.tmp.cleanup()
    def test_presets(self):
        self.assertEqual(len(f.PRESETS),5)
        for preset,cfg in f.PRESETS.items():
            out=self.base/preset
            result=f.create(out,preset,"Test Game")
            self.assertEqual(result["preset"],preset)
            self.assertEqual(result["studio"],"not evaluated")
            self.assertEqual(len(list((out/"src/server/MultiverseFramework").glob("*.luau"))),24)
            self.assertEqual(f.pack.verify(out/"skill-review-pack")["selected"],sorted(cfg["factories"]))
            self.assertTrue((out/"tests/run.luau").is_file())
            mapping=json.loads((out/"default.project.json").read_text())
            self.assertEqual(mapping["tree"]["ServerScriptService"]["$path"],"src/server")
            self.assertFalse((out/".claude").exists())
            self.assertFalse((out/".agents").exists())
    def test_no_overwrite(self):
        out=self.base/"game"
        f.create(out,"arena","Game")
        before=(out/"README.md").read_bytes()
        with self.assertRaises(FileExistsError): f.create(out,"raid","Game")
        self.assertEqual((out/"README.md").read_bytes(),before)
    def test_invalid_names(self):
        for name in ("../escape","bad\nname","",'"injection"',"x"*49):
            with self.assertRaises(ValueError): f.create(self.base/"game","raid",name)
        self.assertFalse((self.base/"game").exists())
    def test_invalid_preset(self):
        with self.assertRaises(ValueError): f.create(self.base/"game","unknown","Game")
    def test_repo_guard(self):
        with self.assertRaises(FileExistsError): f.create(f.REPO/"new-game","raid","Game")
    def test_symlink(self):
        dest=self.base/"target"
        dest.mkdir()
        link=self.base/"link"
        try: link.symlink_to(dest,target_is_directory=True)
        except OSError: self.skipTest("symlinks unavailable")
        with self.assertRaises(FileExistsError): f.create(link,"raid","Game")
        self.assertEqual(list(dest.iterdir()),[])

if __name__=="__main__": unittest.main(verbosity=2)
