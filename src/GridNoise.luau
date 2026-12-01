-- Deterministic integer-grid noise; no Roblox terrain mutation.
local Grid = {}
local function integer(n) return type(n) == "number" and math.abs(n) <= 1000000 and n % 1 == 0 end
function Grid.sample(x, z, seed)
    assert(integer(x) and integer(z) and integer(seed), "grid coordinates out of range")
    local h = (x * 73856093 + z * 19349663 + seed * 83492791) % 2147483647
    h = (h * 48271) % 2147483647
    h = (h * 48271) % 2147483647
    return h / 2147483647
end
return table.freeze(Grid)
