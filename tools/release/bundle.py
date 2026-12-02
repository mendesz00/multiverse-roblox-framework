#!/usr/bin/env python3
"""Build and verify a checksummed preview bundle from tracked public source and CI artifacts."""
import argparse
import hashlib
import json
import os
import re
import stat
import subprocess
import sys
import zipfile
from pathlib import Path, PurePosixPath

ROOT=Path(__file__).resolve().parents[2]
VERSION="0.1.0-alpha.1"
MANIFEST="BUNDLE_MANIFEST.json"
LIMIT=16*1024*1024
TOTAL_LIMIT=64*1024*1024
MAX_FILES=2000
ARTIFACTS={
    "dist":("demo.rbxlx","framework.rbxmx","LICENSE","SHA256SUMS.txt"),
    "skill-dist":("roblox-skill-forge.zip","SHA256SUMS.txt"),
    "project-dist":("arena.zip","raid.zip","tycoon.zip","obby.zip","exploration.zip","SHA256SUMS.txt"),
    "studio-dist":("MultiverseStudioPlugin.rbxm","README.md","LICENSE","SHA256SUMS.txt"),
    "mcp-dist":("server.py","catalog.json","README.md","catalog.html","LICENSE","SHA256SUMS.txt"),
}
def path_name(name):
    if not isinstance(name,str) or not name or "\\" in name or ":" in name:
        raise ValueError("Invalid package path")
    p=PurePosixPath(name)
    if p.is_absolute() or any(x in (".","..") for x in name.split("/")) or p.as_posix()!=name:
        raise ValueError("Unsafe package path")
    return name

def sha(data):
    return hashlib.sha256(data).hexdigest()

def file_bytes(path):
    if path.is_symlink() or not path.is_file() or path.stat().st_size>LIMIT:
        raise ValueError("Invalid or oversized package file")
    return path.read_bytes()

def check_payload(payload):
    if not 1 <= len(payload) <= MAX_FILES or sum(len(v) for v in payload.values())>TOTAL_LIMIT:
        raise ValueError("Bundle size limit exceeded")
    lowered=set()
    for name,data in payload.items():
        path_name(name)
        if name==MANIFEST or len(data)>LIMIT or name.casefold() in lowered:
            raise ValueError("Reserved, duplicate or oversized member")
        lowered.add(name.casefold())

def tracked_source():
    # Read the exact tracked commit, never untracked files or workstation secrets.
    commit=subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip()
    listing=subprocess.check_output(["git","ls-tree","-r","-z",commit],cwd=ROOT)
    payload={}
    for item in listing.split(b"\0"):
        if not item: continue
        head,raw=item.split(b"\t",1)
        mode,kind,oid=head.decode("ascii").split()
        name=path_name(raw.decode("utf-8"))
        if kind!="blob" or mode not in ("100644","100755"):
            raise ValueError("Unexpected tracked file type")
        size=int(subprocess.check_output(["git","cat-file","-s",oid],cwd=ROOT))
        if size>LIMIT: raise ValueError("Tracked file too large")
        payload[name]=subprocess.check_output(["git","cat-file","blob",oid],cwd=ROOT)
    return commit,payload

def build(output):
    output=Path(output)
    if os.path.lexists(output):
        raise FileExistsError("Bundle output exists")
    commit,payload=tracked_source()
    for folder,names in ARTIFACTS.items():
        for name in names:
            dest="builds/"+folder+"/"+name
            if dest in payload:
                raise ValueError("Artifact path conflict")
            payload[dest]=file_bytes(ROOT/folder/name)
    check_payload(payload)
    manifest={"schema":1,"version":VERSION,"source_commit":commit,
              "status":"preview; Studio and real agent activation pending",
              "files":{k:sha(v) for k,v in sorted(payload.items())}}
    output.parent.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(output,"x",compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for name,data in sorted({**payload,MANIFEST:(json.dumps(manifest,sort_keys=True,indent=2)+"\n").encode()}.items()):
            info=zipfile.ZipInfo(name,date_time=(1980,1,1,0,0,0))
            info.compress_type=zipfile.ZIP_DEFLATED
            info.external_attr=(stat.S_IFREG|0o644)<<16
            z.writestr(info,data)
    return verify(output)

def verify(output):
    with zipfile.ZipFile(output) as z:
        entries=z.infolist()
        if len(entries)>MAX_FILES+1 or sum(x.file_size for x in entries)>TOTAL_LIMIT+LIMIT:
            raise ValueError("Bundle exceeds verification limits")
        names={}
        for item in entries:
            name=path_name(item.filename)
            mode=item.external_attr>>16
            if name.casefold() in names or item.is_dir() or stat.S_ISLNK(mode) or item.file_size>LIMIT:
                raise ValueError("Unsafe or duplicate archive member")
            names[name.casefold()]=name
        if MANIFEST not in names.values():
            raise ValueError("Missing manifest")
        manifest=json.loads(z.read(MANIFEST))
        if (not isinstance(manifest,dict) or manifest.get("schema")!=1 or manifest.get("version")!=VERSION
                or not isinstance(manifest.get("source_commit"),str) or not re.fullmatch(r"[0-9a-f]{40}",manifest["source_commit"])
                or not isinstance(manifest.get("files"),dict)):
            raise ValueError("Invalid manifest")
        expected=manifest["files"]
        if set(names.values())!=set(expected)|{MANIFEST} or MANIFEST in expected:
            raise ValueError("Missing or extra bundle members")
        required={"multiverse.py","LICENSE","README.md","src/init.luau","tools/release/bundle.py",
                  "skills/roblox-skill-forge/SKILL.md","docs/catalog.html"}
        required|={"builds/"+folder+"/"+name for folder,items in ARTIFACTS.items() for name in items}
        if not required<=set(expected):
            raise ValueError("Missing required product files")
        for name,value in expected.items():
            path_name(name)
            if not isinstance(value,str) or sha(z.read(name))!=value:
                raise ValueError("Checksum mismatch: "+name)
        return {"version":VERSION,"source_commit":manifest["source_commit"],"files_verified":len(expected),
                "integrity":"passed","authenticity":"not established by unsigned manifest"}

def main():
    cli=argparse.ArgumentParser(description=__doc__)
    sub=cli.add_subparsers(dest="command",required=True)
    for action in ("build","verify"):
        s=sub.add_parser(action);s.add_argument("--archive",required=True)
    args=cli.parse_args()
    try:
        result=build(args.archive) if args.command=="build" else verify(args.archive)
        print(json.dumps(result,indent=2))
        return 0
    except (OSError,ValueError,TypeError,KeyError,zipfile.BadZipFile,subprocess.CalledProcessError) as exc:
        print("Error: "+str(exc),file=sys.stderr)
        return 1

if __name__=="__main__":
    sys.exit(main())
