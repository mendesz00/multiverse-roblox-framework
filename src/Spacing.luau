-- Bounded movement in a 2D plane, preserving a requested stand-off radius.
-- Collision checks, pathfinding and network replication belong to the caller.
local Spacing = {}
local function finite(n) return type(n) == "number" and n == n and math.abs(n) <= 1000000 end
function Spacing.step(x, z, tx, tz, distance, maxStep)
    assert(finite(x) and finite(z) and finite(tx) and finite(tz) and finite(distance) and finite(maxStep)
        and distance >= 0 and maxStep >= 0, "invalid spacing input")
    local dx, dz = tx - x, tz - z
    local length = math.sqrt(dx * dx + dz * dz)
    if length == 0 then
        -- Choose a deterministic direction in an exact overlap.
        return x + math.min(distance, maxStep), z
    end
    local move = math.clamp(length - distance, -maxStep, maxStep)
    return x + dx / length * move, z + dz / length * move
end
return table.freeze(Spacing)
