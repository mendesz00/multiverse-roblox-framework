-- Per-key cooldowns. Use a trusted server clock.
local Cooldown = {}
Cooldown.__index = Cooldown

local function finite(x)
    return type(x) == "number" and x == x and math.abs(x) < math.huge
end

function Cooldown.new(duration, clock)
    assert(finite(duration) and duration > 0, "duration must be positive and finite")
    assert(clock == nil or type(clock) == "function", "invalid clock")
    return setmetatable({duration = duration, clock = clock or os.clock, deadlines = {}}, Cooldown)
end

function Cooldown:remaining(key)
    assert(key ~= nil, "key required")
    local now = self.clock()
    assert(finite(now), "invalid time")
    return math.max(0, (self.deadlines[key] or now) - now)
end

function Cooldown:tryAcquire(key)
    assert(key ~= nil, "key required")
    local now = self.clock()
    assert(finite(now), "invalid time")
    local deadline = self.deadlines[key]
    if deadline and deadline > now then
        return false, deadline - now
    end
    local nextDeadline = now + self.duration
    assert(finite(nextDeadline), "deadline overflow")
    self.deadlines[key] = nextDeadline
    return true, 0
end

function Cooldown:clear(key)
    assert(key ~= nil, "key required")
    self.deadlines[key] = nil
end

function Cooldown:prune()
    local now = self.clock()
    assert(finite(now), "invalid time")
    for key, deadline in pairs(self.deadlines) do
        if deadline <= now then self.deadlines[key] = nil end
    end
end

return Cooldown
