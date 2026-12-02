-- Pure combat math. The server owns all inputs and application of results.
local Combat = {}
local function nonnegative(n)
    return type(n) == "number" and n >= 0 and n < math.huge
end
function Combat.damage(attack, defense, multiplier)
    if multiplier == nil then multiplier = 1 end
    assert(nonnegative(attack) and nonnegative(defense) and nonnegative(multiplier), "invalid stats")
    local value = attack * (100 / (100 + defense)) * multiplier
    assert(nonnegative(value), "damage overflow")
    return value
end
function Combat.apply(health, maxHealth, damage)
    assert(nonnegative(health) and nonnegative(maxHealth) and health <= maxHealth and nonnegative(damage), "invalid health")
    local remaining = math.max(0, health - damage)
    return remaining, health - remaining, remaining == 0
end
return table.freeze(Combat)
