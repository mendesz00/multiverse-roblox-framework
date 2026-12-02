import importlib.util
import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT))
import multiverse as mv
spec=importlib.util.spec_from_file_location("release_bundle",ROOT/"tools/release/bundle.py")
b=importlib.util.module_from_spec(spec)
spec.loader.exec_module(b)

class DistributionTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.base=Path(self.tmp.name)
        self.project=self.base/"game"
        self.project.mkdir()
    def tearDown(self): self.tmp.cleanup()
    def test_doctor(self):
        self.assertTrue(mv.doctor()["python"]["supported"])
        self.assertTrue(all(mv.doctor()["products_present"].values()))
    def test_plan_no_writes(self):
        r=mv.install(self.project,"codex",["combat","qa"])
        self.assertEqual(r["status"],"planned")
        self.assertEqual(list(self.project.iterdir()),[])
    def test_install_both_agents(self):
        for agent,folder in mv.AGENTS.items():
            r=mv.install(self.project,agent,["combat","qa"],True)
            self.assertEqual(r["status"],"installed")
            target=self.project/folder/"skills"
            self.assertEqual(sorted(x.name for x in target.iterdir()),sorted(r["folders"]))
            self.assertTrue((target/"roblox-skill-forge/scripts/forge.py").is_file())
            self.assertTrue((target/"roblox-factory-combat/LICENSE").is_file())
            self.assertFalse((target/"roblox-factory-raid").exists())
    def test_existing_refused(self):
        mv.install(self.project,"codex",["combat"],True)
        target=self.project/".agents/skills/roblox-factory-combat/SKILL.md"
        before=target.read_bytes()
        with self.assertRaises(FileExistsError): mv.install(self.project,"codex",["qa"],True)
        self.assertEqual(target.read_bytes(),before)
    def test_invalid_selection(self):
        for keys in ([],["qa","qa"],["../escape"],list(mv.FACTORIES)[:9]):
            with self.assertRaises(ValueError): mv.install(self.project,"codex",keys,True)
        self.assertEqual(list(self.project.iterdir()),[])
    def test_symlink(self):
        outside=self.base/"outside"
        outside.mkdir()
        try: (self.project/".agents").symlink_to(outside,target_is_directory=True)
        except OSError: self.skipTest("symlinks unavailable")
        with self.assertRaises(ValueError): mv.install(self.project,"codex",["qa"],True)
        self.assertEqual(list(outside.iterdir()),[])
    def test_bad_paths(self):
        for name in ("../x","/etc/passwd","a/../x","a\\b","C:foo","a//b"):
            with self.assertRaises(ValueError): b.path_name(name)
    def fixture(self):
        files={k:b"x" for k in ("multiverse.py","LICENSE","README.md","src/init.luau","tools/release/bundle.py","skills/roblox-skill-forge/SKILL.md","docs/catalog.html")}
        files.update({"builds/"+folder+"/"+name:b"fixture" for folder,names in b.ARTIFACTS.items() for name in names})
        manifest={"schema":1,"version":b.VERSION,"source_commit":"a"*40,"files":{k:b.sha(v) for k,v in files.items()}}
        return files,manifest
    def archive(self,files,manifest,extra=None):
        path=self.base/"test.zip"
        with zipfile.ZipFile(path,"w") as z:
            for name,data in files.items(): z.writestr(name,data)
            z.writestr(b.MANIFEST,json.dumps(manifest))
            if extra: z.writestr(extra,b"x")
        return path
    def test_verify(self):
        files,m=self.fixture()
        self.assertEqual(b.verify(self.archive(files,m))["files_verified"],len(files))
    def test_tamper(self):
        files,m=self.fixture(); files["LICENSE"]=b"tampered"
        with self.assertRaises(ValueError): b.verify(self.archive(files,m))
    def test_extra_and_path_traversal(self):
        files,m=self.fixture()
        for extra in ("extra.txt","../outside","license"):
            with self.assertRaises(ValueError): b.verify(self.archive(files,m,extra))
    def test_missing_product(self):
        files,m=self.fixture(); del files["multiverse.py"]; del m["files"]["multiverse.py"]
        with self.assertRaises(ValueError): b.verify(self.archive(files,m))

if __name__=="__main__": unittest.main(verbosity=2)
