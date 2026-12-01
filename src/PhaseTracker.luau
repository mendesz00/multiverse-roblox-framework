-- Boss phase tracking with descending health thresholds; reports every crossed phase once.
local Phase = {}
Phase.__index = Phase
function Phase.new(thresholds)
    assert(type(thresholds) == "table", "thresholds required")
    local previous = 1
    local copy = {}
    for i, value in ipairs(thresholds) do
        assert(type(value) == "number" and value >= 0 and value < previous, "thresholds must strictly descend")
        copy[i], previous = value, value
    end
    return setmetatable({thresholds = copy, index = 0}, Phase)
end
function Phase:update(healthFraction)
    assert(type(healthFraction) == "number" and healthFraction >= 0 and healthFraction <= 1, "invalid health fraction")
    local crossed = {}
    while self.thresholds[self.index + 1] and healthFraction <= self.thresholds[self.index + 1] do
        self.index += 1
        table.insert(crossed, self.index + 1)
    end
    return self.index + 1, crossed
end
return Phase
