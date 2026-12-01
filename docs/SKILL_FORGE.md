# AI developer toolkit

[Roblox Skill Forge](../skills/roblox-skill-forge/README.md) is a portable Agent Skills authoring workflow for Roblox. It complements the 19 Luau gameplay primitives without adding a runtime dependency. It scans names locally, recommends at most eight domains, generates custom or domain-specific drafts, and validates basic structure.

Installation targets: .claude/skills and .agents/skills. Copy the complete skill directory into a project only after reviewing it. Use the evaluation template to verify selection, rejection, missing-tool behavior, regression and rollback in the actual agent.

Sources: https://developers.openai.com/api/reference/cli, https://developers.openai.com/plugins/build/skills, https://code.claude.com/docs/en/skills, https://agentskills.io/specification.

The framework does not provide an MCP server, autonomous training or background execution. No private game code or project profile is distributed.

Version 1.2 adds 30 portable factory workflows, each with explicit diagnostic inputs, domain procedure and evaluation cases. The CLI supports `factory:DOMAIN` alongside the original 20 domains. All public examples use generic project contracts, not private source or identifiers.
