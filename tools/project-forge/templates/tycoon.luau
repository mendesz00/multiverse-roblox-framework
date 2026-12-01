-- Synthetic credits only; no purchases, DataStore or Robux.
local Rules = {}
function Rules.new() return {credits=0,level=1} end
function Rules.apply(s,action)
    if action=="reset" then s.credits=0; s.level=1; return true end
    if action=="collect" then
        if s.credits>=10000 then return false end
        s.credits=math.min(10000,s.credits+5*s.level)
        return true
    end
    if action=="upgrade" then
        local price=10*s.level
        if s.level>=5 or s.credits<price then return false end
        s.credits-=price; s.level+=1; return true
    end
    return false
end
function Rules.metric(s) return s.credits end
function Rules.describe(s) return string.format("Credits: %d | Income level: %d / 5",s.credits,s.level) end
return Rules
