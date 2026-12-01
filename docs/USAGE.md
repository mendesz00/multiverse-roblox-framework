# Usage / Utilização

Use the modules from trusted server scripts. In Roblox Studio create a folder called MultiverseFramework inside ServerScriptService and add the three ModuleScripts from src, or use Rojo with the included project file.

```lua
local modules = game:GetService("ServerScriptService"):WaitForChild("MultiverseFramework")
local Cooldown = require(modules.Cooldown)
local cooldown = Cooldown.new(1.5)
-- Inside a trusted server handler:
-- if not cooldown:tryAcquire(player.UserId) then return end
```

State machine example:

```lua
local Machine = require(modules.StateMachine)
local npc = Machine.new("idle", {
    idle = {attack = "attack"},
    attack = {finish = "idle"},
})
npc:dispatch("attack")
```

Rate limiting example:

```lua
local Limiter = require(modules.RateLimiter)
local limiter = Limiter.new(5, 2)
-- if not limiter:allow(player.UserId) then return end
```

Use one instance per policy, derive keys from authenticated server context, validate all request data independently, and clear both cooldowns and rate-limit buckets on player removal. Rate limiting does not replace authorization or validation. Inject a finite monotonic clock for deterministic tests.

Run the standalone assertions with a compatible Luau runtime (for example `lune run tests/run.luau`). Runtime and Roblox Studio validation are still pending. No external dependencies are bundled.
