-- Bounded, explicit-tick status duration registry. No automatic damage or replication.
local Effects = {}
Effects.__index = Effects
local function tick(n) return type(n) == "number" and n >= 0 and n <= 1000000000 and n % 1 == 0 end
local function valid(id) return type(id) == "string" and #id > 0 and #id <= 128 end
function Effects.new(capacity)
    assert(tick(capacity) and capacity > 0 and capacity <= 1000,"invalid capacity")
    return setmetatable({capacity=capacity,count=0,now=0,entries={}},Effects)
end
function Effects:advance(now)
    assert(tick(now) and now >= self.now,"time must be monotonic integer ticks")
    self.now = now
    local expired = {}
    for id,deadline in pairs(self.entries) do
        if deadline <= now then
            self.entries[id] = nil
            self.count -= 1
            table.insert(expired,id)
        end
    end
    table.sort(expired)
    return expired
end
function Effects:apply(id,duration)
    assert(valid(id) and tick(duration) and duration > 0 and self.now+duration <= 1000000000,"invalid effect")
    local old = self.entries[id]
    if not old and self.count >= self.capacity then return false end
    if not old then self.count += 1 end
    self.entries[id] = math.max(old or 0,self.now+duration)
    return true
end
function Effects:remaining(id)
    assert(valid(id),"invalid effect id")
    return math.max(0,(self.entries[id] or self.now)-self.now)
end
function Effects:remove(id)
    assert(valid(id),"invalid effect id")
    if not self.entries[id] then return false end
    self.entries[id] = nil
    self.count -= 1
    return true
end
return Effects
