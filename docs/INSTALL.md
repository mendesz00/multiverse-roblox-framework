# Install the framework / Instalação

## Option A: CI-built package

Open the repository's Actions page, select a successful run for the desired commit, then download its framework-build artifact (GitHub sign-in may be required). Extract the archive. The artifact contains the compiled ModuleScript (.rbxmx), demo place (.rbxlx), LICENSE and SHA256SUMS.txt. Verify checksums using sha256sum -c SHA256SUMS.txt from the extracted directory on Linux or Get-FileHash -Algorithm SHA256 on Windows.

In a separate Roblox Studio test place, import framework.rbxmx into ServerScriptService, and require the imported ModuleScript from trusted server scripts. To try the demonstration, open demo.rbxlx and click Play. The CI build does not execute the Roblox engine; verify the actual Studio Output.

## Option B: source

Clone or download source at a specific commit. Install Rojo 7.7.1 and Lune 0.11.1 from their official release pages. Run:
```sh
rojo build demo.project.json -o demo.rbxlx
rojo build default.project.json -o framework.rbxmx
lune run tests/run.luau
lune run tests/expanded.luau
lune run tests/adapters.luau
lune run tests/hardening.luau
lune run tests/integration.luau
lune run tests/properties.luau
```

The package has no runtime third-party dependencies. Do not import a demo into a live game. Wally publication remains disabled until its package validation and maintainer authentication are complete.
