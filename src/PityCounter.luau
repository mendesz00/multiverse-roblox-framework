-- Deterministic hard-pity primitive. Inject trusted random; persistence is caller-owned.
local Pity={}
Pity.__index=Pity
local function integer(n,min,max) return type(n)=="number" and n>=min and n<=max and n%1==0 end
function Pity.new(probability,guarantee,misses)
    if misses==nil then misses=0 end
    assert(type(probability)=="number" and probability>=0 and probability<=1,"invalid probability")
    assert(integer(guarantee,1,1000000) and integer(misses,0,guarantee-1),"invalid pity state")
    return setmetatable({probability=probability,guarantee=guarantee,misses=misses,busy=false},Pity)
end
function Pity:roll(random)
    assert(type(random)=="function" and not self.busy,"invalid or reentrant roll")
    local forced=self.misses+1>=self.guarantee
    local success=forced
    if not forced then
        self.busy=true
        local ok,value=pcall(random)
        self.busy=false
        if not ok then error(value,0) end
        assert(type(value)=="number" and value>=0 and value<1,"invalid random value")
        success=value<self.probability
    end
    if success then self.misses=0 else self.misses+=1 end
    return success,forced,self.misses
end
function Pity:snapshot() return self.misses end
return Pity
