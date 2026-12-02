local A=require("../src/Audit")
local C=require("../src/Catalog")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local serde=require("@lune/serde")
local function node(kind,children) return {kind=kind,children=children or {}} end
local function children(n) return n.children end
local function classify(n) return n.kind end
local rem=node("remote")
local root=node("other",{node("part"),node("module"),rem,node("gui")})
local result=A.scan({root,rem},children,classify,20,4)
assert(result.visited==5 and result.examined==6 and result.counts.remote==1 and not result.truncated)
assert(#A.recommend(result)==8)
assert(string.find(A.report(result),"No names, source",1,true))
local limited=A.scan({root},children,classify,2,4)
assert(limited.visited==2 and limited.truncated)
local depth=A.scan({root},children,classify,20,0)
assert(depth.visited==1 and depth.depthLimited)
local bad=A.scan({root},function() error("private error") end,function() error("private error") end,20,4)
assert(bad.errors==2 and bad.counts.other==1)
assert(not string.find(A.report(bad),"private error",1,true))
local cycle=node("other"); cycle.children={cycle}
assert(A.scan({cycle},children,classify,20,4).visited==1)
assert(not pcall(A.scan,{root},children,classify,0,4))
assert(not pcall(A.scan,{root},children,classify,20,129))
assert(A.scan({},children,classify,20,4).visited==0)
assert(A.scan({node("unknown")},children,classify,20,4).counts.other==1)
local repeated={}
for i=1,100 do repeated[i]=rem end
local duplicates=A.scan(repeated,children,classify,10,4)
assert(duplicates.visited==1 and duplicates.examined==10 and duplicates.truncated)
local factories=serde.decode("json",fs.readFile("skills/roblox-skill-forge/assets/factories.json"))
local presets=serde.decode("json",fs.readFile("tools/project-forge/presets.json"))
local seen={}
for _,entry in ipairs(C.factories) do
    assert(not seen[entry.id] and factories[entry.id] and entry.title==factories[entry.id].goal)
    seen[entry.id]=true
end
for key in pairs(factories) do assert(seen[key]) end
seen={}
for _,key in ipairs(C.presets) do assert(not seen[key] and presets[key]); seen[key]=true end
for key in pairs(presets) do assert(seen[key]) end
seen={}
for _,name in ipairs(C.modules) do assert(not seen[name] and fs.isFile("src/"..name..".luau")); seen[name]=true end
for _,file in ipairs(fs.readDir("src")) do
    if file~="init.luau" and string.sub(file,-5)==".luau" then assert(seen[string.sub(file,1,-6)]) end
end
for _,file in ipairs({"Audit.luau","Catalog.luau","init.server.luau"}) do
    local bytecode=luau.compile(fs.readFile("tools/studio-plugin/src/"..file))
    assert(type(bytecode)=="string" and #bytecode>0)
end
print("Studio Inspector audit, catalog parity and Luau syntax checks passed")
