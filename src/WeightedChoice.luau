-- Inject a trusted random function returning a value in [0, 1).
local Choice = {}
function Choice.pick(entries, random)
    assert(type(entries) == "table" and type(random) == "function", "invalid input")
    local total = 0
    for _, entry in ipairs(entries) do
        local weight = entry.weight
        assert(entry.id ~= nil and type(weight) == "number" and weight >= 0 and weight < math.huge, "invalid weight")
        total += weight
        assert(total < math.huge, "weight overflow")
    end
    if total == 0 then return nil end
    local roll = random()
    assert(type(roll) == "number" and roll >= 0 and roll < 1, "invalid roll")
    local target, accumulated, last = roll * total, 0, nil
    for _, entry in ipairs(entries) do
        if entry.weight > 0 then
            last = entry.id
            accumulated += entry.weight
            if target < accumulated then return entry.id end
        end
    end
    return last
end
return table.freeze(Choice)
