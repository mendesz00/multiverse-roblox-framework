-- In-memory training encounter. Reward is issued once per reset.
local Rules = {}
function Rules.new() return {hp=100,playerHP=100,tokens=0,phase=1} end
function Rules.apply(s,action)
    if action=="reset" then s.hp=100; s.playerHP=100; s.phase=1; return true end
    if s.hp==0 then return false end
    if action=="heal" then s.playerHP=math.min(100,s.playerHP+25); return true end
    if action~="strike" then return false end
    s.hp=math.max(0,s.hp-25)
    s.playerHP=math.max(0,s.playerHP-10)
    s.phase=if s.hp<=25 then 3 elseif s.hp<=75 then 2 else 1
    if s.hp==0 then s.tokens+=1 end
    return true
end
function Rules.metric(s) return s.hp end
function Rules.describe(s) return string.format("Boss HP: %d | Phase: %d | Your HP: %d | Tokens: %d",s.hp,s.phase,s.playerHP,s.tokens) end
return Rules
