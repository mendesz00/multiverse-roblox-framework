-- Bounded fixed-timestep simulation driver. No yielding or reentrant calls.
local FixedStep = {}
FixedStep.__index = FixedStep
local function positive(n) return type(n) == "number" and n > 0 and n < math.huge end
function FixedStep.new(interval, maxSteps)
    assert(positive(interval) and interval >= 0.000001 and interval <= 60, "invalid interval")
    assert(positive(maxSteps) and maxSteps % 1 == 0 and maxSteps <= 1000, "invalid step cap")
    return setmetatable({interval=interval,maxSteps=maxSteps,accumulator=0,tick=0,busy=false}, FixedStep)
end
function FixedStep:advance(dt, callback)
    assert(type(dt) == "number" and dt >= 0 and dt < math.huge, "invalid delta")
    assert(type(callback) == "function" and not self.busy, "invalid or reentrant callback")
    local limit = self.interval * self.maxSteps
    local total = self.accumulator + dt
    local dropped = math.max(0, total - limit)
    self.accumulator = math.min(total, limit)
    self.busy = true
    local steps = 0
    local epsilon = self.interval * 1e-9
    while steps < self.maxSteps and self.accumulator + epsilon >= self.interval do
        self.accumulator = math.max(0, self.accumulator - self.interval)
        self.tick += 1
        steps += 1
        local ok, err = pcall(callback,self.interval,self.tick)
        if not ok then self.busy = false; error(err,0) end
    end
    self.busy = false
    return steps, dropped, math.clamp(self.accumulator / self.interval,0,1)
end
return FixedStep
