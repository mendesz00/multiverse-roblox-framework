-- Run with a compatible standalone Luau runtime, e.g. lune run tests/run.luau.
local Cooldown = require("../src/Cooldown")
local Machine = require("../src/StateMachine")
local Limiter = require("../src/RateLimiter")

local now = 0
local function clock() return now end
local cd = Cooldown.new(2, clock)
assert(cd:tryAcquire("a"))
local accepted, remaining = cd:tryAcquire("a")
assert(not accepted and remaining == 2)
assert(cd:tryAcquire("b"))
now = 2
assert(cd:remaining("a") == 0)
assert(cd:tryAcquire("a"))
cd:clear("a")
assert(cd:remaining("a") == 0)
now = 5
cd:prune()
assert(next(cd.deadlines) == nil)
assert(not pcall(Cooldown.new, 0, clock))

local machine = Machine.new("idle", {
    idle = {attack = "attacking"},
    attacking = {finish = "idle"},
})
assert(not machine:dispatch("finish"))
assert(machine:getState() == "idle")
assert(machine:dispatch("attack"))
assert(machine:getState() == "attacking")
assert(machine:dispatch("finish"))
assert(machine:getState() == "idle")
assert(not pcall(Machine.new, "idle", {idle = {go = "missing"}}))

now = 0
local limiter = Limiter.new(2, 1, clock)
assert(limiter:allow("a"))
assert(limiter:allow("a"))
local ok, retry = limiter:allow("a")
assert(not ok and retry == 1)
assert(limiter:allow("b"))
now = 0.5
assert(not limiter:allow("a"))
now = 1
assert(limiter:allow("a"))
limiter:clear("a")
assert(limiter:allow("a", 2))
assert(not pcall(limiter.allow, limiter, "a", 3))
print("All starter assertions passed")
