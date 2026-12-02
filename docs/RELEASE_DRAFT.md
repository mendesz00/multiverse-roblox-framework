# v0.1.0-alpha.1 — Developer Ecosystem preview

MIT-licensed independent Roblox toolkit: 23 Luau modules, 31 Agent Skills, 30 adaptive factory profiles, five starter project presets, read-only Studio Inspector, read-only MCP server and offline skill directory. Includes a unified CLI and a checksummed preview bundle.

This is a preview, not a stable release. Studio Play, multiplayer, mobile devices, plugin installation, real Claude/Codex activation and Wally registry publication remain separate gates. No external adoption, production readiness or Anthropic eligibility is claimed.

## Maintainer publication

1. Open the successful CI run for the commit to publish. Confirm tests for the framework, Skill Forge, generated projects, Studio Inspector, MCP and distribution passed.
2. Download multiverse-developer-bundle. Verify SHA256SUMS.txt and run the verifier documented in START_HERE.md on the inner ZIP. Review all files and confirm the manifest source commit.
3. Run the manual Studio and agent checklists. If not completed, clearly retain the experimental label and report the missing evidence.
4. Open https://github.com/mendesz00/multiverse-roblox-framework/releases/new and create tag v0.1.0-alpha.1 targeting the exact tested SHA. Mark as pre-release. Attach the inner ZIP and SHA256SUMS.txt. Do not reuse a tag or imply the Wally package is published.
5. Invite genuine developers to report reproducible findings. Do not buy engagement or fabricate adoption.

No tag or GitHub Release is created by the build workflow. Publishing requires the maintainer's explicit release action.
