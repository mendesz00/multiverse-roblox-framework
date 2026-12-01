-- In-memory training round; no actual PvP or hit detection.
local Rules = {}
function Rules.new() return {score=0,guard=false} end
function Rules.apply(s,action)
    if action=="reset" then s.score=0; s.guard=false; return true end
    if s.score>=3 then return false end
    if action=="guard" then s.guard=true; return true end
    if action=="strike" then s.score+=1; s.guard=false; return true end
    return false
end
function Rules.metric(s) return s.score end
function Rules.describe(s) return string.format("Round: %d / 3 strikes | %s",s.score,s.guard and "Guarding" or "Ready") end
return Rules
