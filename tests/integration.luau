-- Integrated deterministic scenario: a server-authoritative training encounter.
local Combat = require("../src/Combat")
local FixedStep = require("../src/FixedStep")
local Status = require("../src/StatusEffects")
local Replay = require("../src/ReplayWindow")
local Inventory = require("../src/Inventory")
local AI = require("../src/UtilityAI")
local Phase = require("../src/PhaseTracker")
local Equipment = require("../src/Equipment")
local Cooldown = require("../src/Cooldown")
local Limiter = require("../src/RateLimiter")
local Choice = require("../src/WeightedChoice")
local clock = 0
local limiter = Limiter.new(5,1,function() return clock end)
local cooldown = Cooldown.new(1,function() return clock end)
local replay = Replay.new(10)
local step = FixedStep.new(0.25,4)
local effects = Status.new(4)
local phases = Phase.new({0.75,0.25})
local inventory = Inventory.new(10)
local stats = Equipment.aggregate({attack=30,defense=0},{hand="training_blade"},{training_blade={slot="hand",bonuses={attack=20}}})
local health,damageEvents = 100,0
local function attack(sequence, actorInRange)
    -- Request ordering, authorization/range and rate limits remain separate checks.
    if not limiter:allow("player") then return false end
    if not replay:accept(sequence) or not actorInRange or health==0 then return false end
    if not cooldown:tryAcquire("player") then return false end
    health = Combat.apply(health,100,Combat.damage(stats.attack,0))
    damageEvents += 1
    phases:update(health/100)
    if health==0 then
        local reward = Choice.pick({{id="training_token",weight=1}},function() return 0 end)
        assert(inventory:add(reward,1))
    end
    return true
end
assert(attack(1,true) and health==50 and damageEvents==1)
assert(not attack(1,true) and not attack(2,true))
assert(effects:apply("stagger",2))
assert(AI.choose({{id="wait",score=function() return 1 end},{id="counter",eligible=function() return effects:remaining("stagger")==0 end,score=function() return 2 end}}, {})=="wait")
assert(step:advance(1,function(dt,tick) clock+=dt; effects:advance(tick) end)==4)
assert(effects:remaining("stagger")==0)
assert(not attack(3,false))
assert(attack(4,true) and health==0 and damageEvents==2)
assert(phases.index==2 and inventory:snapshot().training_token==1)
assert(not attack(5,true) and inventory:snapshot().training_token==1)
print("Integrated training encounter passed")
