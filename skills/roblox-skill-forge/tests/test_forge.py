import importlib.util
import tempfile
import unittest
from pathlib import Path

root=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location("forge",root/"scripts/forge.py")
f=importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)

class ForgeTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.base=Path(self.temp.name)
        self.game=self.base/"game"
        self.game.mkdir()
        (self.game/"BattleEngine.luau").write_text("PRIVATE SENTINEL")
        (self.game/"default.project.json").write_text("{}")
        (self.game/"secret-combat.luau").write_text("SECRET SENTINEL")
        (self.game/".git").mkdir()
        (self.game/".git"/"combat.luau").write_text("hidden")
        self.out=self.base/"review"
    def tearDown(self): self.temp.cleanup()
    def test_meta_skill(self):
        self.assertEqual(f.validate(root)["structure"],"passed")
    def test_scan_privacy(self):
        p=f.scan(self.game)
        self.assertEqual(p["domains"]["combat"],1)
        self.assertTrue(p["flags"]["rojo"])
        self.assertNotIn("BattleEngine",str(p))
        self.assertNotIn("PRIVATE",str(p))
    def test_all_domains(self):
        self.assertEqual(len(f.CATALOG),20)
        for d in f.CATALOG:
            s=f.create(self.game,self.out,d)
            self.assertEqual(f.validate(s)["structure"],"passed")
            for file in s.rglob("*"):
                if file.is_file(): self.assertNotIn("PRIVATE SENTINEL",file.read_text())
    def test_custom(self):
        s=f.create(self.game,self.out,"custom","Pets lifecycle","pets")
        self.assertEqual(s.name,"roblox-pets")
        with self.assertRaises(ValueError): f.create(self.game,self.out,"custom","x","../escape")
    def test_no_overwrite(self):
        s=f.create(self.game,self.out,"combat")
        before=(s/"SKILL.md").read_bytes()
        with self.assertRaises(FileExistsError): f.create(self.game,self.out,"combat")
        self.assertEqual(before,(s/"SKILL.md").read_bytes())
    def test_output_guard(self):
        with self.assertRaises(ValueError): f.create(self.game,self.game/"src","combat")
        with self.assertRaises(ValueError): f.create(self.game,self.game/"src"/".skill-review","combat")
        self.assertTrue(f.create(self.game,self.game/".skill-review","combat").is_dir())
    def test_batch(self):
        results=f.batch(self.game,self.out,2)
        self.assertEqual(len(results),2)
        with self.assertRaises(FileExistsError): f.batch(self.game,self.out,2)
        self.assertEqual(len(list(self.out.iterdir())),2)
    def test_invalid_profile(self):
        with self.assertRaises(ValueError): f.plan({"schema":1,"domains":{"combat":-1}})
        with self.assertRaises(ValueError): f.plan(f.scan(self.game),9)
    def test_validation(self):
        s=f.create(self.game,self.out,"combat")
        (s/"SKILL.md").write_text("---\nname: wrong\ndescription: ok\n---\nbody")
        with self.assertRaises(ValueError): f.validate(s)
    def test_symlink(self):
        target=self.base/"external"
        target.mkdir()
        (target/"combat.luau").write_text("private")
        try: (self.game/"linked").symlink_to(target,target_is_directory=True)
        except OSError: self.skipTest("symlinks unavailable")
        self.assertEqual(f.scan(self.game)["domains"]["combat"],1)

    def test_factory_library(self):
        self.assertEqual(len(f.FACTORIES),30)
        folders=[x for x in (root/"library").iterdir() if x.is_dir()]
        self.assertEqual(len(folders),30)
        for key, cfg in f.FACTORIES.items():
            factory=root/"library"/("roblox-factory-"+key)
            self.assertEqual(f.validate(factory)["structure"],"passed")
            draft=f.create(self.game,self.out,"factory:"+key,"Review a recurring issue","review-"+key)
            body=(draft/"SKILL.md").read_text()
            self.assertIn(cfg["avoid"],body)
            self.assertIn(cfg["inputs"],body)
            for case in cfg["tests"]: self.assertIn(case,body)
            self.assertNotIn("PRIVATE SENTINEL",body)
            self.assertEqual(f.validate(draft)["structure"],"passed")
    def test_factory_requires_scope(self):
        with self.assertRaises(ValueError): f.create(self.game,self.out,"factory:combat")
        with self.assertRaises(ValueError): f.create(self.game,self.out,"factory:unknown","test","x")
        with self.assertRaises(ValueError): f.create(self.game,self.out,"factory:combat","test","../escape")

if __name__=="__main__": unittest.main(verbosity=2)
