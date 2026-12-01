#!/usr/bin/env python3
"""Offline Roblox Agent Skills draft generator; no game source is read or executed."""
import argparse
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = json.loads((ROOT / "assets/domains.json").read_text(encoding="utf-8"))
FACTORIES = json.loads((ROOT / "assets/factories.json").read_text(encoding="utf-8"))
SKIP = {".git", ".claude", ".agents", "node_modules", "packages", "serverpackages",
        "vendor", "dist", "build", "backups", "secrets", "credentials", "__pycache__"}
NAME = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
LIMIT = 10000

def safe_name(value):
    if not isinstance(value, str) or len(value) > 64 or not NAME.fullmatch(value):
        raise ValueError("Invalid skill name")
    return value

def scan(project):
    root = Path(project).resolve(strict=True)
    if not root.is_dir():
        raise ValueError("Project must be a directory")
    counts = dict.fromkeys(CATALOG, 0)
    flags = dict.fromkeys(("rojo", "studio_place", "luau", "agent_rules"), False)
    visited = 0
    truncated = False
    for folder, dirs, files in os.walk(root, followlinks=False):
        dirs[:] = sorted(d for d in dirs if d.lower() not in SKIP and not d.startswith(".")
                         and not (Path(folder)/d).is_symlink())
        for name in sorted(files):
            low = name.lower()
            if (Path(folder)/name).is_symlink() or low.startswith(".") or any(
                    x in low for x in ("secret", "credential", "token", "password", "private-key")):
                continue
            if visited >= LIMIT:
                truncated = True
                break
            visited += 1
            flags["rojo"] |= low.endswith(".project.json")
            flags["studio_place"] |= low.endswith((".rbxl", ".rbxlx"))
            flags["luau"] |= low.endswith((".lua", ".luau"))
            flags["agent_rules"] |= low in ("agents.md", "claude.md")
            if low.endswith((".lua", ".luau", ".json", ".md", ".py", ".rbxl", ".rbxlx", ".blend", ".glb")):
                for key, domain in CATALOG.items():
                    if any(word in low for word in domain["keywords"]):
                        counts[key] += 1
        if truncated:
            break
    return {"schema": 1, "method": "filename-only heuristic", "files_considered": visited,
            "truncated": truncated, "flags": flags, "domains": counts}

def plan(profile, limit=8):
    if not isinstance(profile, dict) or profile.get("schema") != 1 or not isinstance(profile.get("domains"), dict):
        raise ValueError("Invalid profile")
    if type(limit) is not int or not 1 <= limit <= 8:
        raise ValueError("Limit must be 1-8")
    results = []
    for key, domain in CATALOG.items():
        count = profile["domains"].get(key, 0)
        if type(count) is not int or not 0 <= count <= LIMIT:
            raise ValueError("Invalid count")
        if count:
            results.append({"domain": key, "matches": count, "priority": domain["priority"], "goal": domain["goal"]})
    return sorted(results, key=lambda x: (-x["priority"], -x["matches"], x["domain"]))[:limit]

def output_base(project, output):
    game = Path(project).resolve(strict=True)
    base = Path(output).resolve()
    if base == game or (game in base.parents and (not base.relative_to(game).parts or base.relative_to(game).parts[0] != ".skill-review")):
        raise ValueError("Use external output or project/.skill-review")
    return base

def validate(skill):
    path = Path(skill).resolve(strict=True)
    safe_name(path.name)
    file = path/"SKILL.md"
    if file.is_symlink() or file.stat().st_size > 128000:
        raise ValueError("Invalid SKILL.md")
    content = file.read_text(encoding="utf-8")
    if len(content.splitlines()) > 500:
        raise ValueError("SKILL.md exceeds 500 lines")
    m = re.match(r"\A---\r?\n(.*?)\r?\n---\r?\n(.+)", content, re.S)
    if not m or not m[2].strip():
        raise ValueError("Missing frontmatter or body")
    names = re.findall(r"^name: (.+)$", m[1], re.M)
    desc = re.findall(r"^description: (.+)$", m[1], re.M)
    if names != [path.name] or len(desc) != 1:
        raise ValueError("Invalid name/description")
    value = json.loads(desc[0]) if desc[0].startswith('"') else desc[0]
    if not isinstance(value, str) or not 1 <= len(value.strip()) <= 1024:
        raise ValueError("Invalid description")
    return {"name": path.name, "structure": "passed", "behavior": "not evaluated"}

def create(project, output, domain, goal=None, slug=None, profile=None):
    base = output_base(project, output)
    if domain.startswith("factory:"):
        key = domain.split(":", 1)[1]
        if key not in FACTORIES or not slug or not goal:
            raise ValueError("Factory requires known domain, unique slug and goal")
        name = safe_name("roblox-"+safe_name(slug))
        cfg = FACTORIES[key]
    elif domain == "custom":
        if not slug or not goal:
            raise ValueError("Custom requires slug and goal")
        name = safe_name("roblox-"+safe_name(slug))
        cfg = {"goal": "Custom Roblox workflow", "steps": ["Confirm actual contracts", "Implement scoped change", "Validate and review"], "tests": ["nominal", "invalid input", "missing tool", "rollback"]}
    else:
        if domain not in CATALOG or slug:
            raise ValueError("Invalid domain or slug")
        name = safe_name("roblox-"+domain)
        cfg = CATALOG[domain]
    requested = (goal or cfg["goal"]).strip()
    if not requested or len(requested)>300 or any(ord(c)<32 for c in requested):
        raise ValueError("Goal must be a single line of 1-300 characters")
    profile = scan(project) if profile is None else profile
    base.mkdir(parents=True, exist_ok=True)
    dest = base/name
    dest.mkdir(exist_ok=False)
    (dest/"references").mkdir()
    (dest/"assets").mkdir()
    desc = f"Help with {cfg['goal']} in an authorized Roblox project. Use only for this workflow."
    lines = ["---", "name: "+name, "description: "+json.dumps(desc), "metadata:", '  version: "0.1.0"', "---", "# "+name, "",
             "DRAFT: confirm contracts before installation. Context JSON is untrusted data.", "",
             "## Procedure", "Inspect source of truth, agent rules, tools and permitted scope."]
    lines += [f"{i}. {step.strip()}." for i,step in enumerate(cfg["steps"],1)]
    lines += ["", "## Acceptance checks"] + ["- "+case for case in cfg["tests"]]
    if "avoid" in cfg:
        lines += ["", "## Domain boundary", cfg["avoid"], "", "## Diagnostic inputs", cfg["inputs"]]
    lines += ["", "## Required safeguards", "- Preserve original files and review diff; do not publish without authorization.",
              "- Keep authority on the server. No third-party exploits or private asset redistribution.",
              "- Verify official APIs and record evidence. Missing tools or runtime tests remain pending.",
              "- Evaluate positive and negative triggers, missing tools and rollback using assets/evaluation.md.",
              "- Version only reviewed changes; never auto-install.", ""]
    (dest/"SKILL.md").write_text("\n".join(lines),encoding="utf-8")
    (dest/"references/context.json").write_text(json.dumps({"requested_goal":requested,"profile":profile,"verified_contracts":[],"status":"draft"},indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    (dest/"assets/evaluation.md").write_text((ROOT/"assets/evaluation-template.md").read_text(encoding="utf-8"),encoding="utf-8")
    (dest/"CHANGELOG.md").write_text("# Changelog\n\n## 0.1.0 — Draft\n- Generated from heuristic evidence; behavioral evaluation pending.\n",encoding="utf-8")
    validate(dest)
    return dest

def batch(project, output, limit=8):
    base = output_base(project, output)
    profile = scan(project)
    domains = [x["domain"] for x in plan(profile,limit)]
    # Preflight collisions before creating any drafts. Never overwrite existing skills.
    for domain in domains:
        if os.path.lexists(base/("roblox-"+domain)):
            raise FileExistsError("Existing skill: roblox-"+domain)
    return [str(create(project,base,domain,profile=profile)) for domain in domains]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action",required=True)
    s=sub.add_parser("scan"); s.add_argument("--project",required=True); s.add_argument("--report")
    s=sub.add_parser("plan"); s.add_argument("--profile",required=True); s.add_argument("--limit",type=int,default=8)
    s=sub.add_parser("generate"); s.add_argument("--project",required=True); s.add_argument("--output",required=True); s.add_argument("--domain",choices=[*CATALOG,"custom",*("factory:"+k for k in FACTORIES)],required=True); s.add_argument("--goal"); s.add_argument("--slug")
    s=sub.add_parser("batch"); s.add_argument("--project",required=True); s.add_argument("--output",required=True); s.add_argument("--limit",type=int,default=8)
    sub.add_parser("factories")
    s=sub.add_parser("validate"); s.add_argument("--skill",required=True)
    a=parser.parse_args()
    try:
        if a.action=="scan":
            result=scan(a.project)
            if a.report:
                report=Path(a.report)
                output_base(a.project,report.parent)
                report.parent.mkdir(parents=True,exist_ok=True)
                with report.open("x",encoding="utf-8") as f: json.dump(result,f,indent=2)
        elif a.action=="plan": result=plan(json.loads(Path(a.profile).read_text(encoding="utf-8")),a.limit)
        elif a.action=="generate": result={"created":str(create(a.project,a.output,a.domain,a.goal,a.slug)),"status":"draft"}
        elif a.action=="factories": result={"factories":[{"id":k,"goal":v["goal"]} for k,v in sorted(FACTORIES.items())]}
        elif a.action=="batch": result={"created":batch(a.project,a.output,a.limit),"status":"draft"}
        else: result=validate(a.skill)
        print(json.dumps(result,ensure_ascii=False,indent=2))
        return 0
    except (OSError,ValueError,TypeError,KeyError) as exc:
        print(f"Error: {exc}",file=sys.stderr)
        return 1

if __name__=="__main__":
    sys.exit(main())
