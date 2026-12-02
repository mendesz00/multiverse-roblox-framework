#!/usr/bin/env python3
"""Local Multiverse launcher. No network, shell evaluation or automatic activation."""
import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parent
SKILL = ROOT / "skills/roblox-skill-forge"
FACTORIES = json.loads((SKILL / "assets/factories.json").read_text(encoding="utf-8"))
AGENTS = {"claude": ".claude", "codex": ".agents"}
ROUTES = {
    "skill": SKILL / "scripts/forge.py",
    "pack": SKILL / "scripts/pack.py",
    "project": ROOT / "tools/project-forge/project_forge.py",
    "mcp": ROOT / "tools/mcp-server/server.py",
    "verify-bundle": ROOT / "tools/release/bundle.py",
}

def doctor():
    return {
        "python": {"version": sys.version.split()[0], "supported": sys.version_info >= (3, 10)},
        "commands_on_path": {name: shutil.which(name) is not None for name in
                             ("rojo", "lune", "claude", "codex", "git")},
        "products_present": {key: path.is_file() for key, path in ROUTES.items()},
        "studio_runtime": "not checked",
        "note": "PATH detection is not a version, installation or runtime compatibility test.",
    }

def select(keys):
    if not keys or len(keys) > 8 or len(set(keys)) != len(keys):
        raise ValueError("Select 1-8 distinct factory IDs")
    if any(key not in FACTORIES for key in keys):
        raise ValueError("Unknown factory ID")
    return sorted(keys)

def checked_path(base, *parts):
    """Refuse symlinks/junctions in the project-relative destination chain."""
    current = base
    for part in parts:
        current = current / part
        if current.is_symlink() or (hasattr(current, "is_junction") and current.is_junction()):
            raise ValueError("Linked destination refused")
        if current.exists() and not current.is_dir():
            raise ValueError("Destination component is not a directory")
        if current.resolve() != base.joinpath(*current.relative_to(base).parts):
            raise ValueError("Destination redirects outside the expected path")
    return current

def skill_plan(project, agent, factories):
    raw = Path(project)
    if raw.is_symlink():
        raise ValueError("Linked project root refused")
    root = raw.resolve(strict=True)
    if not root.is_dir():
        raise ValueError("Project must be an existing directory")
    # Never install into the distributed toolkit itself.
    if root == ROOT or ROOT in root.parents:
        raise ValueError("Select a separate project outside the toolkit")
    if agent not in AGENTS:
        raise ValueError("Unknown agent")
    keys = select(factories)
    target = checked_path(root, AGENTS[agent], "skills")
    names = ["roblox-skill-forge"] + ["roblox-factory-" + k for k in keys]
    for name in names:
        candidate = target / name
        if os.path.lexists(candidate):
            raise FileExistsError("Existing skill directory: " + name)
    return root, target, keys, names

def collect_install_files(keys):
    # Meta-skill needs its complete library for local generation and catalog references.
    # Only the chosen factory folders are separately exposed to the agent.
    payload = {}
    allowed_meta = ("SKILL.md", "README.md", "assets/domains.json", "assets/factories.json",
                    "assets/evaluation-template.md", "references/quality.md",
                    "scripts/forge.py", "scripts/pack.py", "library/README.md")
    paths = list(allowed_meta) + ["library/roblox-factory-"+k+"/SKILL.md" for k in sorted(FACTORIES)]
    for rel in paths:
        source = SKILL / rel
        if any(x.is_symlink() for x in [source, *source.parents] if x == SKILL or SKILL in x.parents):
            raise ValueError("Linked source refused")
        if not source.is_file() or source.stat().st_size > 128000:
            raise ValueError("Missing or oversized trusted skill source: " + rel)
        payload["roblox-skill-forge/"+rel] = source.read_bytes()
    license_file = ROOT/"LICENSE"
    if license_file.is_symlink() or not license_file.is_file():
        raise ValueError("Missing license")
    license_bytes = license_file.read_bytes()
    payload["roblox-skill-forge/LICENSE"] = license_bytes
    for key in keys:
        name = "roblox-factory-"+key
        payload[name+"/SKILL.md"] = payload["roblox-skill-forge/library/"+name+"/SKILL.md"]
        payload[name+"/LICENSE"] = license_bytes
    return payload

def install(project, agent, factories, apply=False):
    root,target,keys,names = skill_plan(project,agent,factories)
    payload = collect_install_files(keys)
    result = {"agent":agent, "destination":str(target), "folders":names,
              "files":len(payload), "status":"planned",
              "note":"No agent configuration or game code is changed. Review the skills before activating them."}
    if not apply:
        return result
    # Explicit invocation only. Preflight everything before exclusive creation.
    target.mkdir(parents=True,exist_ok=True)
    for name in names:
        checked_path(root, AGENTS[agent], "skills")
        (target/name).mkdir(exist_ok=False)
    for rel,data in sorted(payload.items()):
        file = target / rel
        file.parent.mkdir(parents=True,exist_ok=True)
        with file.open("xb") as stream:
            stream.write(data)
    result["status"] = "installed"
    return result

def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    # Forward to fixed local scripts using argv arrays, not a shell.
    if argv and argv[0] in ROUTES:
        route = argv.pop(0)
        if route == "mcp" and argv:
            print("MCP accepts no arguments",file=sys.stderr)
            return 2
        if route == "verify-bundle":
            argv.insert(0,"verify")
        return subprocess.call([sys.executable,str(ROUTES[route]),*argv],
                               env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
    parser=argparse.ArgumentParser(description=__doc__,epilog="Other commands: skill, pack, project, mcp, verify-bundle (forward --help to each).")
    sub=parser.add_subparsers(dest="command",required=True)
    sub.add_parser("doctor")
    sub.add_parser("catalog")
    s=sub.add_parser("install-skills",help="Plan or explicitly copy reviewed skills into a new agent skill directory")
    s.add_argument("--project",required=True)
    s.add_argument("--agent",required=True,choices=sorted(AGENTS))
    s.add_argument("--factory",action="append",required=True,choices=sorted(FACTORIES))
    s.add_argument("--apply",action="store_true",help="Explicitly approve the planned copy")
    args=parser.parse_args(argv)
    try:
        if args.command=="doctor":
            output=doctor()
        elif args.command=="catalog":
            output={"factories":[{"id":k,"goal":v["goal"]} for k,v in sorted(FACTORIES.items())],
                    "products":["framework","skill-forge","project-forge","studio-inspector","mcp-server"]}
        else:
            output=install(args.project,args.agent,args.factory,args.apply)
        print(json.dumps(output,indent=2))
        return 0
    except (OSError,ValueError,TypeError,KeyError) as exc:
        print("Error: "+str(exc),file=sys.stderr)
        if getattr(args,"apply",False):
            print("Inspect any partially created folders before retrying; no overwrite is performed.",file=sys.stderr)
        return 1

if __name__=="__main__":
    sys.exit(main())
