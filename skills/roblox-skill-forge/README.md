# Roblox Skill Forge 1.1

Portable meta-skill and offline draft generator for Roblox development. This repository edition is an evolved implementation of the original V1 ZIP, with batch planning and stronger output boundaries. It has 20 domains, custom workflows, deterministic filename-only scanning and structural validation. No source file content is read. The generator neither executes game code nor accesses the network.

## Installation

Clone this repository. Review the entire skills/roblox-skill-forge directory, then copy it into your target project:
- Claude Code: .claude/skills/roblox-skill-forge/
- Codex: .agents/skills/roblox-skill-forge/

Restart the agent. Ask it to use roblox-skill-forge to audit the project and generate drafts based on observed contracts. Python 3.10+ is optional for the CLI; no dependencies.

```sh
python scripts/forge.py scan --project /path/to/game
python scripts/forge.py batch --project /path/to/game --output /path/to/review --limit 4
python scripts/forge.py generate --project /path/to/game --output /path/to/review --domain custom --slug pets --goal "Validate pet lifecycle"
python scripts/forge.py validate --skill /path/to/review/roblox-pets
python tests/test_forge.py
```

Review and refine drafts before installation. A filename-based match is not semantic evidence. The scanner returns counts and flags, not filenames or code. Goals are stored as untrusted contextual data. Never distribute project-specific context without review. Batch is limited to eight drafts, refuses existing directories, and is not a transaction if a filesystem error occurs mid-run.

## Português

Copie a pasta completa para o diretório do agente. Execute os comandos a partir da pasta da skill. O gerador cria drafts, nunca altera código do jogo ou instala skills automaticamente. A adaptação real exige análise do agente e testes comportamentais. Leia SKILL.md e references/quality.md.

No Claude/Codex activation or Studio behavior is claimed until independently evaluated. MIT license of the repository applies.

## Download a verified CI build

Open [GitHub Actions](https://github.com/mendesz00/multiverse-roblox-framework/actions), choose a successful run for the desired commit, and download the roblox-skill-forge artifact. GitHub login may be required. Extract the artifact wrapper, verify the SHA-256 checksum of roblox-skill-forge.zip, then extract that ZIP and review the complete skill folder before copying it to the agent directory. CI runs the Python tests against the extracted portable package. Artifacts expire after 30 days; the source remains available at the commit. On Windows use Get-FileHash -Algorithm SHA256 and compare its output with SHA256SUMS.txt. On Linux use sha256sum -c SHA256SUMS.txt.
