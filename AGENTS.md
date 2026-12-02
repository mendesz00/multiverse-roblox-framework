# Agent guidance

This is the independent public framework, not the private game.

- Never import private game source, secrets, protected assets, proprietary configurations or code without redistribution rights.
- Keep modules independently testable and dependencies minimal. Use trusted server identity, clocks and inputs.
- Add tests for regressions and failure paths; execute all six test scripts and both Rojo builds. Report actual CI links and outcomes.
- Treat performance measurements as workload-specific; do not claim Roblox FPS or production readiness from Lune benchmarks.
- Do not manufacture project stars, contributors, downloads, dependencies or eligibility evidence.
- Keep Wally publication disabled until package review and maintainer authorization.

- For Skill Forge changes run python3 -m unittest discover -s skills/roblox-skill-forge/tests -v; keep generated drafts and private profiles out of source control. Structural tests are not agent activation tests.

- Project Forge: run tools/project-forge/tests/test_project_forge.py and generate/build all five presets in disposable directories; do not modify existing games or auto-install staged skills.

- Studio Inspector: run lune run tools/studio-plugin/tests/run.luau and compile the plugin model. Keep it read-only, no source reads, HTTP, place mutations or persistent reports. Manual Studio installation remains a separate gate.

- MCP: run python3 tools/mcp-server/tests/test_server.py. No execution, network, arbitrary paths or project writes. Keep static catalogs in sync and distinguish handshake tests from real host compatibility.

- Distribution: run python tools/release/tests/test_distribution.py, verify the full bundle on CI, and preserve unsigned-manifest limitations. The CLI defaults to an installation plan; explicit --apply copies only new folders. No automatic release or production publication.

- Run tests/adversarial.luau with the other Luau suites. Transaction and reward primitives are in-memory; document persistence/authority boundaries. Keep Studio and MCP catalogs synchronized with src.
