-- Ordered checkpoint prototype; actual course geometry is caller-owned.
local Rules = {}
local order={first=1,second=2,finish=3}
function Rules.new() return {checkpoint=0} end
function Rules.apply(s,action)
    if action=="reset" then s.checkpoint=0; return true end
    if order[action]~=s.checkpoint+1 then return false end
    s.checkpoint+=1
    return true
end
function Rules.metric(s) return s.checkpoint end
function Rules.describe(s) return string.format("Checkpoints: %d / 3",s.checkpoint) end
return Rules
