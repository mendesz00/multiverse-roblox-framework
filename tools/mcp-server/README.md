# Multiverse MCP Server 0.1

Read-only, standard-library Python 3.10+ stdio server for the legacy MCP handshake family (2024-11-05 through 2025-11-25). It exposes five catalog tools, accepts bounded inputs and does not receive filesystem paths, execute commands, connect to Studio, access the network or modify projects. Newer stateless protocol support is not implemented. Client compatibility must be checked in each host.

## Connect locally

Review the code. Use an absolute path to server.py and your Python interpreter. Example Codex and Claude Code CLI commands (adapt to installed client versions):

```sh
codex mcp add multiverse-roblox -- python /absolute/path/tools/mcp-server/server.py
claude mcp add --transport stdio multiverse-roblox -- python /absolute/path/tools/mcp-server/server.py
```

Restart or refresh your client. Ask to list the public catalog, find factory combat and inspect a project preset. No secret or project contents are needed. On Windows use your actual Python executable and quote paths containing spaces. Do not enable unrelated permissions.

Run from the repository root: python tools/mcp-server/tests/test_server.py. CI tests the JSON-RPC handshake, stdio subprocess, invalid inputs, catalog consistency and tool calls. Actual Claude/Codex activation is not established by those tests. The MCP server is not the Roblox Studio MCP connector and cannot edit or observe a place.

Specifications: https://modelcontextprotocol.io/specification/2025-11-25/basic/lifecycle and https://modelcontextprotocol.io/specification/2025-11-25/basic/transports and https://modelcontextprotocol.io/specification/2025-11-25/server/tools.
