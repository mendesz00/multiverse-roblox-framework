# Compatibility matrix

The Linux CI validates standalone Luau behavior, Rojo builds and Python tools. The separate CLI portability job tests the Python distribution functions on Linux, Windows and macOS. Check the individual job status for a specific commit before claiming a pass.

| Component | Automated checks | Manual gate |
| --- | --- | --- |
| Framework | Lune unit, property and integration tests | Studio Play and multiplayer |
| Skill Forge | Python generation, validation and pack tests | Claude Code and Codex activation |
| Project Forge | Generated rules tests and Rojo builds | Actual gameplay and touch UI |
| Studio Inspector | Audit logic, syntax and model build | Dock installation and runtime |
| MCP | JSON-RPC handshake, subprocess and input validation | Real MCP hosts |
| Distribution | ZIP manifest and CLI installation safety | User environment install |

Doctor checks PATH presence, not installed tool versions or engine functionality. No runtime check uses a production place. Python 3.10+ is required. The Python launcher has no external package dependencies.
