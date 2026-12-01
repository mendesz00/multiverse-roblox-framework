# v0.1.0-alpha.1 — initial preview

MIT-licensed independent Luau toolkit with 19 server gameplay primitives, deterministic standalone tests, benchmarks, documentation, and a compiled Studio demonstration. Includes bounded task processing, combat math, NPC scoring, spatial indexing, status effects, inventory, equipment, cooldowns and rate limiting.

The preview is intended for evaluation in isolated projects. It is not a stable release, not a production anti-cheat system and not yet validated in a Roblox Studio multiplayer session. No registry package or external usage is claimed.

## Maintainer release steps

1. Confirm the latest CI run passed and download framework-build.
2. Run the Studio manual checklist in docs/DEMO.md; report actual results.
3. Use the repository Releases page to create a prerelease named v0.1.0-alpha.1, targeting the tested commit. Attach framework.rbxmx, demo.rbxlx, LICENSE and SHA256SUMS.txt from that exact run.
4. Keep Wally publishing disabled until package layout and authentication are verified.
5. Invite genuine users to test the preview and open reproducible issues.

Do not reuse an existing tag for different code.
