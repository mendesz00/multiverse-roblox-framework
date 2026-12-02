-- Integer-tick startup, active, recovery and cancellation contract.
local Timeline={}
Timeline.__index=Timeline
local function tick(n) return type(n)=="number" and n>=0 and n<=1000000000 and n%1==0 end
function Timeline.new(startup,active,recovery)
    assert(tick(startup) and tick(active) and active>0 and tick(recovery),"invalid durations")
    assert(startup+active+recovery<=1000000000,"duration overflow")
    return setmetatable({startup=startup,active=active,recovery=recovery,now=0,start=nil},Timeline)
end
function Timeline:phase()
    if self.start==nil then return "idle" end
    local elapsed=self.now-self.start
    if elapsed<self.startup then return "startup" end
    if elapsed<self.startup+self.active then return "active" end
    if elapsed<self.startup+self.active+self.recovery then return "recovery" end
    return "idle"
end
function Timeline:advance(now)
    assert(tick(now) and now>=self.now,"nonmonotonic time")
    self.now=now
    if self:phase()=="idle" then self.start=nil end
    return self:phase()
end
function Timeline:begin()
    if self:phase()~="idle" then return false end
    if self.now+self.startup+self.active+self.recovery>1000000000 then return false end
    self.start=self.now
    return true
end
function Timeline:cancel()
    -- Only startup can be cancelled by this generic policy.
    if self:phase()~="startup" then return false end
    self.start=nil
    return true
end
return Timeline
