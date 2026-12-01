local FixedStep = require("../src/FixedStep")
local Hash = require("../src/SpatialHash")
local Effects = require("../src/StatusEffects")
local Window = require("../src/ReplayWindow")
local Queue = require("../src/WorkQueue")
local Inventory = require("../src/Inventory")
local Limiter = require("../src/RateLimiter")
local function near(a,b) return math.abs(a-b) < 1e-8 end
local f = FixedStep.new(0.1,3)
local ticks = {}
local n,drop = f:advance(0.05,function() error("unexpected tick") end)
assert(n==0 and drop==0)
n,drop = f:advance(0.26,function(dt,tick) assert(dt==0.1); table.insert(ticks,tick) end)
assert(n==3 and near(drop,0.01) and ticks[3]==3)
assert(not pcall(f.advance,f,0.1,function() error("intentional") end))
assert(f:advance(0.1,function() end)==1)
assert(not pcall(f.advance,f,0/0,function() end))
local h = Hash.new(10,3)
assert(h:upsert("a",-1,0) and h:upsert("b",1,0) and h:upsert("c",100,100))
assert(not h:upsert("d",0,0))
assert(table.concat(h:query(0,0,1),",")=="a,b")
assert(h:upsert("a",99,99))
assert(table.concat(h:query(0,0,1),",")=="b")
assert(h:remove("c") and not h:remove("c") and h.count==2)
assert(not pcall(h.query,h,0,0,1000000))
local e = Effects.new(2)
assert(e:apply("slow",5) and e:apply("shield",3))
assert(not e:apply("third",4))
e:advance(2)
assert(e:apply("slow",1) and e:remaining("slow")==3)
assert(table.concat(e:advance(3),",")=="shield")
assert(e:apply("third",2))
assert(table.concat(e:advance(5),",")=="slow,third")
assert(e.count==0 and not pcall(e.advance,e,4))
local w = Window.new(5)
assert(w:accept(1) and not w:accept(1) and not w:accept(0))
assert(not w:accept(7) and w:accept(6))
assert(not w:accept(0/0) and not w:accept(6.5))
local q = Queue.new(3)
for i=1,10000 do
    assert(q:push(function() end))
    assert(q:drain(1)==1)
end
assert(q:size()==0 and q.head<=3 and q.tail<=3)
assert(q:push(function() assert(q:push(function() end)) end))
assert(q:drain(3)==1 and q:size()==1 and q:drain(3)==1)
assert(q:push(function() q:drain(1) end))
local _,errors=q:drain(1)
assert(#errors==1 and q:size()==0)
-- Model-based inventory test with deterministic small integer PRNG.
local seed=12345
local function rnd(limit) seed=(seed*48271)%2147483647; return seed%limit+1 end
local inv=Inventory.new(20)
local model,total={},0
for i=1,3000 do
    local id=tostring(rnd(5))
    local quantity=rnd(5)
    local old=model[id] or 0
    if rnd(2)==1 then
        local expected=total+quantity<=20
        assert(inv:add(id,quantity)==expected)
        if expected then model[id]=old+quantity; total+=quantity end
    else
        local expected=old>=quantity
        assert(inv:remove(id,quantity)==expected)
        if expected then model[id]=old-quantity; total-=quantity end
    end
    assert(inv.total==total)
    local snap=inv:snapshot()
    for k=1,5 do assert((snap[tostring(k)] or 0)==(model[tostring(k)] or 0)) end
end
local now=0
local limiter=Limiter.new(1,1,function() return now end)
assert(limiter:allow("x"))
now=1
assert(limiter:allow("x"))
now=0
assert(not limiter:allow("x"))
now=1
assert(not limiter:allow("x"))
now=2
assert(limiter:allow("x"))
print("Hardening assertions passed (10,000 queue iterations; 3,000 inventory operations)")
