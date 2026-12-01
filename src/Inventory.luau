-- In-memory bounded stack inventory; persistence and authorization are caller-owned.
local Inventory = {}
Inventory.__index = Inventory
local function count(n) return type(n) == "number" and n >= 1 and n <= 1000000000 and n % 1 == 0 end
function Inventory.new(capacity)
    assert(count(capacity), "invalid capacity")
    return setmetatable({capacity = capacity, total = 0, items = {}}, Inventory)
end
function Inventory:add(id, quantity)
    assert(type(id) == "string" and #id > 0 and count(quantity), "invalid item")
    if quantity > self.capacity - self.total then return false end
    self.items[id] = (self.items[id] or 0) + quantity
    self.total += quantity
    return true
end
function Inventory:remove(id, quantity)
    assert(type(id) == "string" and #id > 0 and count(quantity), "invalid item")
    local old = self.items[id] or 0
    if old < quantity then return false end
    self.items[id] = if old == quantity then nil else old - quantity
    self.total -= quantity
    return true
end
function Inventory:snapshot() return table.clone(self.items) end
return Inventory
