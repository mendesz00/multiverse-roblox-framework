-- Per-attack, bounded deduplication for server-confirmed targets.
-- A claim is not a geometry, permission or damage check.
local Hit = {}
Hit.__index=Hit
local function valid(s) return type(s)=="string" and #s>=1 and #s<=128 end
local function tick(n) return type(n)=="number" and n>=0 and n<=1000000000 and n%1==0 end
function Hit.new(maxAttacks,maxTargets)
    assert(tick(maxAttacks) and maxAttacks>=1 and maxAttacks<=10000,"invalid attack capacity")
    assert(tick(maxTargets) and maxTargets>=1 and maxTargets<=1000,"invalid target capacity")
    assert(maxAttacks*maxTargets<=100000,"combined capacity too large")
    return setmetatable({maxAttacks=maxAttacks,maxTargets=maxTargets,attacks={},count=0,now=0},Hit)
end
function Hit:advance(now)
    assert(tick(now) and now>=self.now,"nonmonotonic time")
    self.now=now
    local removed=0
    for key,attack in pairs(self.attacks) do
        if attack.expires<=now then
            self.attacks[key]=nil
            self.count-=1
            removed+=1
        end
    end
    return removed
end
function Hit:begin(attackId,lifetime)
    assert(valid(attackId) and tick(lifetime) and lifetime>0 and self.now+lifetime<=1000000000,"invalid attack")
    if self.attacks[attackId] or self.count>=self.maxAttacks then return false end
    self.attacks[attackId]={expires=self.now+lifetime,targets={},count=0}
    self.count+=1
    return true
end
function Hit:claim(attackId,targetId)
    assert(valid(attackId) and valid(targetId),"invalid identity")
    local attack=self.attacks[attackId]
    if not attack or attack.expires<=self.now or attack.targets[targetId] or attack.count>=self.maxTargets then return false end
    attack.targets[targetId]=true
    attack.count+=1
    return true
end
-- Use fresh server-generated attack IDs; an expired ID is not a permanent replay record.
return Hit
