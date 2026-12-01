# Multiverse Roblox Framework

A modular Luau toolkit for Roblox developers. The initial scope is small: reusable cooldown management, finite-state machines and server-side rate limiting.

**Status:** experimental / pre-release. No production-readiness or performance claims are made. The project is publicly visible; redistribution licensing is pending maintainer approval. No source code, assets, identifiers or configuration from any private game are included.

## Quick start

Copy the modules under `src/` into a ModuleScript folder in ServerScriptService, or use the included Rojo project to build a test place. See [usage examples](docs/USAGE.md) and [runtime assertions](tests/run.luau).

## Roadmap

- [ ] Validate the first modules in Luau and Roblox Studio.
- [ ] Document and approve an explicit open-source license before redistribution.
- [ ] Add deterministic combat primitives, NPC decision scoring and party management after separate design and testing.
- [ ] Publish a tagged release after independent review.

Contributions should address real use cases. See [CONTRIBUTING](CONTRIBUTING.md) and [SECURITY](SECURITY.md).

## Português

Biblioteca modular em Luau para Roblox. Versão experimental, independente de jogos privados. A primeira etapa prioriza componentes pequenos, configuráveis e testáveis. A licença ainda depende da aprovação do mantenedor.
