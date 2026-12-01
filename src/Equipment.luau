-- Aggregate stat bonuses from a caller-owned catalog. No ownership or persistence.
local Equipment = {}
local function finite(n) return type(n) == "number" and n == n and math.abs(n) < math.huge end
function Equipment.aggregate(base, equipped, catalog)
    assert(type(base) == "table" and type(equipped) == "table" and type(catalog) == "table", "invalid input")
    local result, used = {}, {}
    for stat, value in pairs(base) do
        assert(type(stat) == "string" and finite(value), "invalid base stat")
        result[stat] = value
    end
    -- Sort slots so floating-point addition order is reproducible.
    local slots = {}
    for slot in pairs(equipped) do
        assert(type(slot) == "string", "invalid slot")
        table.insert(slots, slot)
    end
    table.sort(slots)
    for _, slot in ipairs(slots) do
        local itemId = equipped[slot]
        assert(type(itemId) == "string" and not used[itemId], "invalid or duplicate item")
        local item = catalog[itemId]
        assert(type(item) == "table" and item.slot == slot and type(item.bonuses) == "table", "incompatible item")
        used[itemId] = true
        for stat, value in pairs(item.bonuses) do
            assert(result[stat] ~= nil and finite(value), "unknown or invalid stat")
            local sum = result[stat] + value
            assert(finite(sum), "stat overflow")
            result[stat] = sum
        end
    end
    return result
end
return table.freeze(Equipment)
