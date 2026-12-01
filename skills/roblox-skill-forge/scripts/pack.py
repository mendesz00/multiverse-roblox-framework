#!/usr/bin/env python3
"""Export reviewed factory selections to a fresh staging directory; never install."""
import argparse
import hashlib
import json
import sys
from pathlib import Path
import forge

ROOT = forge.ROOT
MAX_FILE = 128000

def digest(content):
    return hashlib.sha256(content).hexdigest()

def read_regular(path):
    if path.is_symlink() or not path.is_file() or path.stat().st_size > MAX_FILE:
        raise ValueError("Invalid or oversized file: "+path.name)
    return path.read_bytes()

def safe_selection(selected):
    if not selected or len(selected) > len(forge.FACTORIES) or len(set(selected)) != len(selected):
        raise ValueError("Choose unique factory IDs")
    if any(key not in forge.FACTORIES for key in selected):
        raise ValueError("Unknown factory")
    return sorted(selected)

def export(output, selected):
    selected = safe_selection(selected)
    dest = Path(output).resolve()
    if dest == ROOT or ROOT in dest.parents:
        raise ValueError("Use a staging directory outside the Skill Forge source")
    if dest.exists() or Path(output).is_symlink():
        raise FileExistsError("Output already exists")
    payload = {}
    for key in selected:
        name = "roblox-factory-"+key
        source = ROOT/"library"/name
        if source.is_symlink() or (ROOT/"library").is_symlink():
            raise ValueError("Symlink source refused")
        forge.validate(source)
        payload[f"skills/{name}/SKILL.md"] = read_regular(source/"SKILL.md")
    license_path = ROOT/"LICENSE"
    if not license_path.is_file():
        license_path = ROOT.parents[1]/"LICENSE"
    payload["LICENSE"] = read_regular(license_path)
    payload["README.md"] = (
        "# Selected Roblox factory skills\n\n"
        "Requires Roblox Skill Forge 1.2 or newer for CLI generation. "
        "Review the files and the license. Copy selected individual folders from skills/ "
        "to the agent's project skill directory only after approval. "
        "This export never installs or activates skills.\n"
    ).encode("utf-8")
    manifest = {"schema": 1, "selected": selected, "files": {k:digest(v) for k,v in sorted(payload.items())}}
    dest.parent.mkdir(parents=True,exist_ok=True)
    dest.mkdir(exist_ok=False)
    # Exclusive file creation; partial output remains visible if a write fails.
    for name, data in payload.items():
        path=dest/name
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open("xb") as stream: stream.write(data)
    with (dest/"manifest.json").open("x",encoding="utf-8") as stream:
        json.dump(manifest,stream,indent=2,sort_keys=True)
        stream.write("\n")
    return verify(dest)

def verify(output):
    raw=Path(output)
    if raw.is_symlink(): raise ValueError("Symlink pack refused")
    dest=raw.resolve(strict=True)
    manifest=json.loads(read_regular(dest/"manifest.json"))
    if not isinstance(manifest,dict) or manifest.get("schema")!=1 or not isinstance(manifest.get("selected"),list):
        raise ValueError("Invalid manifest")
    selected=safe_selection(manifest["selected"])
    expected={"LICENSE","README.md",*[f"skills/roblox-factory-{k}/SKILL.md" for k in selected]}
    if not isinstance(manifest.get("files"),dict) or set(manifest["files"])!=expected:
        raise ValueError("Unexpected manifest file list")
    allowed_dirs={"skills",*[f"skills/roblox-factory-{k}" for k in selected]}
    observed=set()
    # Enumerate only the two expected directory levels, and refuse symlinks.
    for entry in dest.iterdir():
        if entry.is_symlink(): raise ValueError("Symlink refused")
        if entry.is_dir():
            if entry.name!="skills": raise ValueError("Unexpected directory")
            for child in entry.iterdir():
                rel=child.relative_to(dest).as_posix()
                if child.is_symlink() or not child.is_dir() or rel not in allowed_dirs:
                    raise ValueError("Unexpected skill directory")
                for item in child.iterdir():
                    if item.is_symlink() or not item.is_file(): raise ValueError("Unexpected skill entry")
                    observed.add(item.relative_to(dest).as_posix())
        elif entry.is_file(): observed.add(entry.name)
        else: raise ValueError("Unexpected entry")
    if observed!=expected|{"manifest.json"}:
        raise ValueError("Pack has missing or extra files")
    for name in sorted(expected):
        if digest(read_regular(dest/name))!=manifest["files"][name]:
            raise ValueError("Checksum mismatch: "+name)
    for key in selected:
        forge.validate(dest/"skills"/("roblox-factory-"+key))
    return {"selected":selected,"files_verified":len(expected),"integrity":"passed","behavior":"not evaluated"}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    sub=parser.add_subparsers(dest="action",required=True)
    s=sub.add_parser("export")
    s.add_argument("--output",required=True)
    choice=s.add_mutually_exclusive_group(required=True)
    choice.add_argument("--factory",action="append",choices=sorted(forge.FACTORIES))
    choice.add_argument("--all",action="store_true")
    s=sub.add_parser("verify"); s.add_argument("--output",required=True)
    a=parser.parse_args()
    try:
        result=export(a.output,list(forge.FACTORIES) if a.all else a.factory) if a.action=="export" else verify(a.output)
        print(json.dumps(result,indent=2))
        return 0
    except (OSError,ValueError,TypeError,KeyError) as exc:
        print(f"Error: {exc}",file=sys.stderr)
        return 1

if __name__=="__main__": sys.exit(main())
