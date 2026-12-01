# Usage / Utilização

Clone or download this repository. For a standalone demonstration, use `rojo build demo.project.json -o demo.rbxlx`, open the generated place in Studio and click Play. The demo is isolated and does not persist anything.

The package is a ModuleScript with its child modules. Require it from server-only code:

```lua
local F = require(game:GetService("ServerScriptService").MultiverseFramework)
local cooldown = F.Cooldown.new(1.5)
local limiter = F.RateLimiter.new(5, 2)
-- In a trusted server handler, derive key from the actual Player:
-- if not limiter:allow(player.UserId) then return end
-- if not cooldown:tryAcquire(player.UserId) then return end
```

Validate authorization, ownership, range, types and game state independently. Clear cooldown and limiter keys when players leave. Do not trust client damage, clock, or target identity.

Run standalone checks: `lune run tests/hardening.luau` in addition to `lune run tests/run.luau` `lune run tests/expanded.luau` and `lune run tests/adapters.luau`. See API.md for each component and RELEASE_CHECKLIST.md for unverified steps.

Para testar: abra a demo em um place separado, use Play e confira a janela Output. Não execute em um jogo de produção antes de validar todos os contratos.

See INSTALL.md for the five-script test sequence and compiled artifacts. The integration test exercises a deterministic training encounter, not Roblox networking.
