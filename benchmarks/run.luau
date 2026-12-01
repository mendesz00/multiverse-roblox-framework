local Queue = require("../src/WorkQueue")
local Hash = require("../src/SpatialHash")
local function measure(name,fn)
    local start=os.clock()
    local operations=fn()
    local elapsed=os.clock()-start
    print(string.format("%s: %d operations; %.6f seconds",name,operations,elapsed))
end
measure("queue",function()
    local q=Queue.new(64)
    local function noop() end
    for i=1,100000 do assert(q:push(noop)); assert(q:drain(1)==1) end
    return 100000
end)
measure("spatial query",function()
    local h=Hash.new(10,10000)
    for x=1,100 do for z=1,100 do assert(h:upsert(x..":"..z,x*5,z*5)) end end
    for i=1,10000 do local r=h:query(i%500,i%500,10); assert(type(r)=="table") end
    return 10000
end)
