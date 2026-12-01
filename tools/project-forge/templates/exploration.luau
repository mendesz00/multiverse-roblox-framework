-- Unique discovery prototype. Marker placement is separate.
local Rules = {}
local allowed={forest=true,cave=true,peak=true}
function Rules.new() return {visited={},count=0} end
function Rules.apply(s,action)
    if action=="reset" then s.visited={}; s.count=0; return true end
    if not allowed[action] or s.visited[action] then return false end
    s.visited[action]=true; s.count+=1; return true
end
function Rules.metric(s) return s.count end
function Rules.describe(s) return string.format("Discoveries: %d / 3",s.count) end
return Rules
