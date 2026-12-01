-- Reproducible property checks against independent reference calculations.
local Hash = require("../src/SpatialHash")
local Combat = require("../src/Combat")
local Spacing = require("../src/Spacing")
local Layout = require("../src/GridLayout")
local seed = 731
local function rnd(n) seed=(seed*48271)%2147483647; return seed%n end
local hash=Hash.new(10,128)
local model={}
for i=1,128 do
    local x,z=rnd(201)-100,rnd(201)-100
    local id=tostring(i)
    model[id]={x=x,z=z}
    assert(hash:upsert(id,x,z))
end
for i=1,250 do
    local x,z,r=rnd(201)-100,rnd(201)-100,rnd(25)
    local expected={}
    for id,p in pairs(model) do
        if (p.x-x)^2+(p.z-z)^2<=r*r then table.insert(expected,id) end
    end
    table.sort(expected)
    assert(table.concat(hash:query(x,z,r),",")==table.concat(expected,","))
end
for i=1,500 do
    local a,d,m=rnd(10000),rnd(10000),rnd(10)
    local low=Combat.damage(a,d,m)
    local high=Combat.damage(a,d+1,m)
    assert(high<=low and low>=0 and low<=a*m)
    local x,z,tx,tz=rnd(201)-100,rnd(201)-100,rnd(201)-100,rnd(201)-100
    local wanted,budget=rnd(50),rnd(20)
    local nx,nz=Spacing.step(x,z,tx,tz,wanted,budget)
    local before=math.sqrt((x-tx)^2+(z-tz)^2)
    local after=math.sqrt((nx-tx)^2+(nz-tz)^2)
    assert(math.sqrt((nx-x)^2+(nz-z)^2)<=budget+1e-8)
    assert(math.abs(after-wanted)<=math.abs(before-wanted)+1e-8)
    local width,minCell,gap=rnd(2000),rnd(200)+1,rnd(20)
    local columns,cell=Layout.columns(width,minCell,gap,8)
    assert(columns>=1 and columns<=8 and cell>=0)
    assert(math.abs(columns*cell+(columns-1)*gap-width)<1e-8)
end
print("Property checks passed (250 spatial queries; 500 combat/spacing/layout cases)")
