-- Single-server party membership. Callers must validate identities and consent.
local Party = {}
Party.__index = Party
local function valid(id) return type(id) == "number" and id >= 1 and id <= 9007199254740991 and id % 1 == 0 end
function Party.new(leader, capacity)
    assert(valid(leader) and valid(capacity) and capacity <= 100, "invalid party")
    return setmetatable({leader = leader, capacity = capacity, members = {leader}}, Party)
end
function Party:add(actor, member)
    if self.leader == nil or actor ~= self.leader or not valid(member) or #self.members >= self.capacity or table.find(self.members, member) then return false end
    table.insert(self.members, member)
    return true
end
function Party:leave(member)
    local index = table.find(self.members, member)
    if not index then return false end
    table.remove(self.members, index)
    if self.leader == member then self.leader = self.members[1] end
    return true
end
function Party:snapshot() return table.clone(self.members), self.leader end
return Party
