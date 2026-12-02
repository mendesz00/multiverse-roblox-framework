# Multiverse Roblox Framework

[![Luau validation](https://github.com/mendesz00/multiverse-roblox-framework/actions/workflows/ci.yml/badge.svg)](https://github.com/mendesz00/multiverse-roblox-framework/actions/workflows/ci.yml) [![MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[Quickstart em português](docs/QUICKSTART_PT_BR.md) · [Interactive demo](docs/DEMO.md) · [Community](docs/COMMUNITY.md)

Experimental, dependency-free Luau primitives for Roblox game servers. Built independently; no private game source or assets are distributed. Licensed under MIT.

## AI developer toolkit

[Roblox Skill Forge](skills/roblox-skill-forge/README.md) — a portable meta-skill and offline generator for Claude Code and Codex, with 20 heuristic domains, [30 adaptive factory skills](skills/roblox-skill-forge/library/README.md), bounded batch generation and custom drafts. Review generated skills before installation. [Integration guide](docs/SKILL_FORGE.md).

## Project generator

[Roblox Project Forge](tools/project-forge/README.md) generates five isolated Rojo starter prototypes (arena, raid, tycoon, obby, exploration) with gameplay rules, server interactions, HUD, standalone tests and staged adaptive skills. No existing game is modified.

## Studio plugin

[Multiverse Studio Inspector](tools/studio-plugin/README.md) provides a local read-only docked inventory and catalog. No source or project data is uploaded or modified. Download its CI-built model and validate installation in an isolated Studio project.

## MCP and skill directory

[Multiverse MCP Server](tools/mcp-server/README.md) exposes five read-only catalog tools via local stdio. [Interactive skill directory](docs/catalog.html) is an offline searchable HTML page; download and open locally. Neither installs skills or accesses game data.

## Modules

| Module | Purpose |
| --- | --- |
| Cooldown | Per-key action deadlines |
| RateLimiter | Per-key token buckets |
| StateMachine | Deterministic event transitions |
| Combat | Damage and health math |
| UtilityAI | Deterministic utility action selection |
| Inventory | Bounded stack inventory |
| Party | In-memory membership and leadership |
| WeightedChoice | Weighted selection with injected random source |
| WorkQueue | Bounded FIFO work per tick |
| PhaseTracker | Monotonic boss phase transitions |
| GridNoise | Seeded integer-grid noise sample |
| Equipment | Deterministic stat aggregation |
| AnimationPlan | Animation intent selection |
| Spacing | Bounded planar approach and retreat |
| GridLayout | Responsive grid sizing |
| FixedStep | Bounded simulation timestep |
| SpatialHash | Bounded planar proximity index |
| StatusEffects | Deterministic status duration tracking |
| ReplayWindow | Monotonic per-session sequence validation |
| TransactionLedger | Bounded in-memory idempotent transfers |
| HitRegistry | Per-attack target deduplication |
| PityCounter | Deterministic hard-pity counter |
| ActionTimeline | Integer-tick attack phases |

## Unified distribution

[Start here](docs/START_HERE.md) — use `python multiverse.py doctor`, `catalog`, `project list`, or plan a selected skill installation with `install-skills`. Download the unified preview bundle from a successful CI run. [Compatibility matrix](docs/COMPATIBILITY.md).

## Start

[Installation guide](docs/INSTALL.md) · [Validation evidence](docs/VALIDATION.md) · [Download CI builds](https://github.com/mendesz00/multiverse-roblox-framework/actions)

The demo contains an interactive training construct with server-side checks, health phases and an in-memory reward. Studio validation is still pending. Clone the repository. Run `rojo build demo.project.json -o demo.rbxlx` and open the resulting file in Roblox Studio; click Play and inspect Output. Or import the ModuleScripts into a server-only folder; keep the package entry point as its parent ModuleScript.

Run the test scripts with Lune:

```sh
lune run tests/run.luau
lune run tests/expanded.luau
lune run tests/adapters.luau
lune run tests/hardening.luau
lune run tests/integration.luau
lune run tests/properties.luau
lune run tests/adversarial.luau
```

See [security boundaries](docs/THREAT_MODEL.md) and [benchmark instructions](docs/BENCHMARKS.md). The CI workflow, if enabled, records results. See [usage](docs/USAGE.md), [API](docs/API.md), [limitations](docs/RELEASE_CHECKLIST.md), [contributing](CONTRIBUTING.md), [security](SECURITY.md).

Wally metadata is prepared but publishing is disabled until package validation and maintainer authentication. Do not assume the package is available on a registry.

## Português

Biblioteca experimental com 23 componentes Luau independentes para servidores Roblox. Sem dependências de terceiros no código da biblioteca. A demo Rojo e os testes devem ser executados antes de uso em produção. Não é um motor AAA completo: são componentes pequenos para construir sistemas maiores.

[Guia de uso e contribuições](docs/USAGE.md) · [Licença MIT](LICENSE)
