local Ledger=require("../src/TransactionLedger")
local Hit=require("../src/HitRegistry")
local Pity=require("../src/PityCounter")
local Timeline=require("../src/ActionTimeline")
local Combat=require("../src/Combat")
local Rate=require("../src/RateLimiter")

local initial={a=50,b=50}
local l=Ledger.new(initial,3)
initial.a=0
assert(l:balance("a")==50)
local ok,reason=l:transfer("r1","a","b",10)
assert(ok and reason=="applied")
ok,reason=l:transfer("r1","a","b",10)
assert(ok and reason=="duplicate" and l:balance("a")==40 and l:balance("b")==60)
ok,reason=l:transfer("r1","a","b",11)
assert(not ok and reason=="conflict")
assert(not l:transfer("r2","a","b",41))
assert(not l:transfer("r2","a","a",1))
assert(not l:transfer("r2","a","unknown",1))
assert(not pcall(l.transfer,l,"bad","a","b",0/0))
assert(not pcall(l.transfer,l,"bad","a","b",1.5))
assert(l:transfer("r2","b","a",15))
assert(l:transfer("r3","a","b",1))
assert(not l:transfer("r4","b","a",1))
assert(l:transfer("r1","a","b",10))
local snap=l:snapshot(); snap.a=0
assert(l:balance("a")+l:balance("b")==100)
local cap=Ledger.new({a=1,b=1000000000},1)
assert(not cap:transfer("x","a","b",1) and cap:balance("a")==1)
-- Independent model: conservation, duplicate safety, unsuccessful transfers unchanged.
local model={a=500,b=500,c=500}
local ledger=Ledger.new(model,3000)
local seed=7
local function random(n) seed=(seed*48271)%2147483647; return seed%n end
local ids={"a","b","c"}
for i=1,2500 do
    local from,to=ids[random(3)+1],ids[random(3)+1]
    local amount=random(50)+1
    local expected=from~=to and model[from]>=amount
    local applied=ledger:transfer(tostring(i),from,to,amount)
    assert(applied==expected)
    if expected then
        model[from]-=amount; model[to]+=amount
        assert(ledger:transfer(tostring(i),from,to,amount))
    end
    local snapshot=ledger:snapshot()
    assert(snapshot.a==model.a and snapshot.b==model.b and snapshot.c==model.c)
    assert(snapshot.a+snapshot.b+snapshot.c==1500)
end
local h=Hit.new(2,2)
assert(h:begin("attack",3) and not h:begin("attack",4))
assert(h:claim("attack","x") and not h:claim("attack","x"))
assert(h:claim("attack","y") and not h:claim("attack","z"))
assert(h:begin("other",5) and not h:begin("third",4))
assert(h:advance(2)==0 and h:advance(3)==1)
assert(not h:claim("attack","z") and h:begin("third",1))
assert(h:advance(5)==2 and h.count==0)
assert(not pcall(h.advance,h,4))
assert(not pcall(Hit.new,10000,1000))
local p=Pity.new(0,3)
local function fail() return 0.99 end
assert(not p:roll(fail) and p:snapshot()==1)
assert(not p:roll(fail) and p:snapshot()==2)
local success,forced,misses=p:roll(function() error("forced roll must not use RNG") end)
assert(success and forced and misses==0)
assert(not pcall(p.roll,p,function() return 0/0 end) and p:snapshot()==0)
assert(not pcall(p.roll,p,function() error("fail") end) and p:snapshot()==0)
assert(not pcall(p.roll,p,function() return p:roll(fail) end) and p:snapshot()==0)
assert(Pity.new(1,5):roll(fail))
for i=1,3000 do
    local yes,hard=p:roll(fail)
    assert(yes==(i%3==0) and hard==yes)
end
local t=Timeline.new(2,3,4)
assert(t:phase()=="idle" and t:begin() and t:phase()=="startup")
assert(not t:begin() and t:cancel() and t:phase()=="idle")
assert(t:begin() and t:advance(1)=="startup" and t:advance(2)=="active")
assert(not t:cancel() and t:advance(4)=="active")
assert(t:advance(5)=="recovery" and not t:begin())
assert(t:advance(9)=="idle" and t:begin())
assert(t:advance(99)=="idle" and not pcall(t.advance,t,98))
assert(Timeline.new(0,1,0):begin())
assert(not pcall(Combat.damage,1,1,false))
assert(not pcall(Rate.new(1,1).allow,Rate.new(1,1),"k",false))
print("Adversarial checks passed (2500 ledger operations; 3000 pity rolls; timeline and hit boundaries)")
