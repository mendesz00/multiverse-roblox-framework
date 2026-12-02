import io
import json
import subprocess
import sys
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
import server as s

def msg(method,params=None,i=1):
    out={"jsonrpc":"2.0","method":method}
    if i is not None: out["id"]=i
    if params is not None: out["params"]=params
    return out
def init(version="2025-11-25"):
    return msg("initialize",{"protocolVersion":version,"clientInfo":{"name":"test","version":"1"},"capabilities":{}})
def ready():
    session=s.Session()
    session.dispatch(init())
    session.dispatch(msg("notifications/initialized",i=None))
    return session

class Tests(unittest.TestCase):
    def test_handshake(self):
        for version in s.PROTOCOLS:
            session=s.Session()
            self.assertEqual(session.dispatch(msg("tools/list"))["error"]["code"],-32002)
            self.assertEqual(session.dispatch(init(version))["result"]["protocolVersion"],version)
            self.assertIsNone(session.dispatch(msg("notifications/initialized",i=None)))
            self.assertEqual(len(session.dispatch(msg("tools/list"))["result"]["tools"]),5)
        self.assertEqual(s.Session().dispatch(init("unknown"))["result"]["protocolVersion"],s.PROTOCOLS[-1])
    def test_all_factories(self):
        for key in s.CATALOG["factories"]: self.assertEqual(s.call("factory_details",{"id":key})["id"],key)
        self.assertEqual(len(s.call("catalog_overview",{})["factories"]),30)
    def test_presets(self):
        for key in s.CATALOG["presets"]: self.assertEqual(s.call("project_preset",{"id":key})["studio"],"not evaluated")
    def test_search(self):
        result=s.call("search_factories",{"query":"combat","limit":1})
        self.assertEqual(len(result["results"]),1)
        self.assertEqual(s.call("search_factories",{"query":"zzzzzzzzzz"})["results"],[])
    def test_recommendations(self):
        self.assertEqual(s.call("recommend_factories",{"remotes":1,"gui":0,"parts":0,"scripts":0})["candidates"],["security","network"])
    def test_untrusted_args(self):
        for name,args in [("factory_details",{"id":"../../.env"}),("catalog_overview",{"path":"/etc/passwd"}),("search_factories",{"query":"x","limit":True}),("search_factories",{"query":"x"*201}),("recommend_factories",{"remotes":-1,"gui":0,"parts":0,"scripts":0})]:
            with self.assertRaises(ValueError): s.call(name,args)
    def test_no_write_tools(self):
        session=ready()
        self.assertEqual(session.dispatch(msg("tools/call",{"name":"execute_shell"}))["error"]["code"],-32602)
        self.assertTrue(session.dispatch(msg("tools/call",{"name":"factory_details","arguments":{"id":"../../secret"}}))["result"]["isError"])
    def test_invalid_messages(self):
        session=ready()
        self.assertEqual(session.dispatch([])["error"]["code"],-32600)
        self.assertEqual(session.dispatch(msg("tools/list",[]))["error"]["code"],-32602)
        self.assertEqual(session.dispatch(msg("missing"))["error"]["code"],-32601)
        self.assertIsNone(session.dispatch(msg("notifications/cancelled",i=None)))
    def test_stdio_subprocess(self):
        messages=[init(),msg("notifications/initialized",i=None),msg("tools/list",i=2),msg("tools/call",{"name":"factory_details","arguments":{"id":"combat"}},3)]
        data="\n".join(json.dumps(x) for x in messages)+"\n"
        proc=subprocess.run([sys.executable,str(ROOT/"server.py")],input=data,text=True,capture_output=True,timeout=10,check=True)
        replies=[json.loads(x) for x in proc.stdout.splitlines()]
        self.assertEqual([x["id"] for x in replies],[1,2,3])
        self.assertFalse(replies[2]["result"]["isError"])
    def test_transport_bounds(self):
        out=io.BytesIO()
        s.serve(io.BytesIO(b"bad json\n"+b"x"*(s.MAX_LINE+1)+b"\n"),out)
        replies=[json.loads(x) for x in out.getvalue().splitlines()]
        self.assertEqual(len(replies),2)
        self.assertEqual(replies[0]["error"]["code"],-32700)
    def test_catalog_parity(self):
        repo=ROOT.parents[1]
        self.assertEqual(s.CATALOG["factories"],json.loads((repo/"skills/roblox-skill-forge/assets/factories.json").read_text()))
        presets=json.loads((repo/"tools/project-forge/presets.json").read_text())
        self.assertEqual(set(presets),set(s.CATALOG["presets"]))
        for key,v in presets.items():
            self.assertEqual(s.CATALOG["presets"][key],{k:v[k] for k in ("title","summary","factories")})
        self.assertEqual(s.CATALOG["modules"],sorted(x.stem for x in (repo/"src").glob("*.luau") if x.stem!="init"))

if __name__=="__main__": unittest.main(verbosity=2)
