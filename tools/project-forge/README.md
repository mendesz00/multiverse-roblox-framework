# Roblox Project Forge 0.1

Generate a fresh, isolated educational Roblox prototype from one of five presets. Each contains a Rojo DataModel mapping, 23 reusable Luau components, preset-specific gameplay rules, server-authoritative proximity interactions, a read-only HUD, generated standalone assertions and a checksummed selection of relevant adaptive factory skills.

| Preset | Demonstrated mechanic |
| --- | --- |
| arena | Training strikes and guard state |
| raid | Boss phases and exactly-once reward per encounter |
| tycoon | Synthetic income and bounded upgrades |
| obby | Ordered checkpoint progression |
| exploration | Unique marker discoveries |

Requirements: Python 3.10+, no Python dependencies; Rojo and Lune for builds and tests. Run from the repository root:

```sh
python tools/project-forge/project_forge.py list
python tools/project-forge/project_forge.py new --preset raid --name "Training Raid" --output ../training-raid
cd ../training-raid
lune run tests/run.luau
rojo build -o demo.rbxlx
```

Open the demo in a separate Studio session. Walk to markers, activate prompts and observe the HUD. State resets on disconnect; no persistent data, assets from private games, real purchases or custom remotes. These are starting prototypes, not complete production games. Skills are staged for review and never installed automatically. The script refuses an existing output directory or a location within the toolkit repository; filesystem failure may leave a partial new directory. The manifest records generated files and hashes, not authenticity.

## Português

Escolha um gênero, gere um projeto em pasta nova e use o Rojo para compilar. As skills sugeridas ficam em skill-review-pack e exigem revisão manual. Não sincronize o protótipo em um jogo existente. Testes de Studio e multiplayer continuam necessários.
