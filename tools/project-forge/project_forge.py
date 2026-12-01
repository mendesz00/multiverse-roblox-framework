#!/usr/bin/env python3
"""Generate isolated Roblox starter projects; no network access or in-place edits."""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[1]
SKILLS=REPO/"skills/roblox-skill-forge"
PRESETS=json.loads((ROOT/"presets.json").read_text(encoding="utf-8"))
sys.path.insert(0,str(SKILLS/"scripts"))
import pack

def source(path):
    if path.is_symlink() or not path.is_file() or path.stat().st_size>128000:
        raise ValueError("Invalid template: "+path.name)
    return path.read_bytes()

def validate_name(name):
    if not isinstance(name,str) or not re.fullmatch(r"[A-Za-z][A-Za-z0-9 -]{0,47}",name):
        raise ValueError("Name must be 1-48 ASCII letters, digits, spaces or hyphens, beginning with a letter")
    return name

def quote(value):
    return json.dumps(value,ensure_ascii=True)

def create(output,preset,name):
    name=validate_name(name)
    if preset not in PRESETS: raise ValueError("Unknown preset")
    raw=Path(output)
    out=raw.resolve()
    if raw.is_symlink() or out.exists() or out==REPO or REPO in out.parents:
        raise FileExistsError("Choose a fresh directory outside the toolkit repository")
    cfg=PRESETS[preset]
    payload={}
    for path in sorted((REPO/"src").glob("*.luau")):
        payload["src/server/MultiverseFramework/"+path.name]=source(path)
    if len(payload)<2 or "src/server/MultiverseFramework/init.luau" not in payload:
        raise ValueError("Framework modules missing")
    payload["src/server/Rules.luau"]=source(ROOT/"templates"/(preset+".luau"))
    payload["src/server/Bootstrap.server.luau"]=source(ROOT/"templates/Bootstrap.server.luau")
    payload["src/client/Hud.client.luau"]=source(ROOT/"templates/Hud.client.luau")
    actions=", ".join("{id="+quote(k)+",label="+quote(v)+"}" for k,v in cfg["actions"])
    payload["src/server/Config.luau"]=("return {Title="+quote(name)+",Actions={"+actions+"}}\n").encode()
    tree={"name":name,"tree":{"$className":"DataModel","ServerScriptService":{"$className":"ServerScriptService","$path":"src/server"},"StarterPlayer":{"$className":"StarterPlayer","StarterPlayerScripts":{"$className":"StarterPlayerScripts","$path":"src/client"}}}}
    payload["default.project.json"]=(json.dumps(tree,indent=2)+"\n").encode()
    checks=["local R = require('../src/server/Rules')","local state=R.new()","local independent=R.new()","local initial=R.metric(independent)"]
    for action,ok,metric in cfg["checks"]:
        checks.append("assert(R.apply(state,"+quote(action)+")=="+str(ok).lower()+")")
        checks.append("assert(R.metric(state)=="+str(metric)+")")
    checks+=["assert(R.metric(independent)==initial)","assert(not R.apply(state,'unknown-action'))","assert(type(R.describe(state))=='string')","print('Generated preset checks passed: "+preset+"')"]
    payload["tests/run.luau"]=("\n".join(checks)+"\n").encode()
    payload["LICENSE"]=source(REPO/"LICENSE")
    payload[".gitignore"]=b"*.rbxl\n*.rbxlx\n.env\n.env.*\n.skill-review/\n"
    payload["AGENTS.md"]=b"# Project agent rules\n\nUse server authority; preserve original assets; test before changes. No production publish or persistence changes without authorization. Review staged skills before installation.\n"
    payload["README.md"]=(f"# {name}\n\n{cfg['summary']}\n\n"
        "Generated educational prototype. No private game assets, production persistence or real purchases.\n\n"
        "Run lune run tests/run.luau; run rojo build -o demo.rbxlx; open demo.rbxlx in an isolated Roblox Studio session and click Play. Approach markers and inspect the HUD.\n\n"
        "Review the staged factory skills in skill-review-pack; install manually only if approved. The meta-skill and CLI are distributed separately.\n\n"
        "Actual Studio, mobile and multiplayer behavior must be validated. Standalone tests do not prove those properties.\n").encode()
    out.parent.mkdir(parents=True,exist_ok=True)
    out.mkdir(exist_ok=False)
    for key,data in sorted(payload.items()):
        path=out/key
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open("xb") as stream: stream.write(data)
    result=pack.export(out/"skill-review-pack",cfg["factories"])
    manifest={"schema":1,"preset":preset,"name":name,"factories":result["selected"],
              "files":{k:hashlib.sha256(v).hexdigest() for k,v in sorted(payload.items())}}
    (out/"project-forge.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")
    return {"project":str(out),"preset":preset,"files":len(payload),"factories":result["selected"],"studio":"not evaluated"}

def main():
    cli=argparse.ArgumentParser(description=__doc__)
    sub=cli.add_subparsers(dest="command",required=True)
    sub.add_parser("list")
    s=sub.add_parser("new"); s.add_argument("--preset",required=True,choices=sorted(PRESETS)); s.add_argument("--name",required=True); s.add_argument("--output",required=True)
    a=cli.parse_args()
    try:
        result={"presets":PRESETS} if a.command=="list" else create(a.output,a.preset,a.name)
        print(json.dumps(result,indent=2))
        return 0
    except (OSError,ValueError,TypeError,KeyError) as exc:
        print("Error: "+str(exc),file=sys.stderr)
        return 1

if __name__=="__main__": sys.exit(main())
