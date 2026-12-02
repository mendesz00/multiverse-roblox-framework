-- Pure bounded traversal over an injected tree. No Roblox globals or source reads.
local Audit = {}
local kinds = {"script","localScript","module","part","remote","gui","other"}
function Audit.scan(roots, children, classify, limit, maxDepth)
    assert(type(roots)=="table" and type(children)=="function" and type(classify)=="function","invalid adapters")
    assert(type(limit)=="number" and limit>=1 and limit<=20000 and limit%1==0,"invalid visit budget")
    assert(type(maxDepth)=="number" and maxDepth>=0 and maxDepth<=128 and maxDepth%1==0,"invalid depth")
    local result={visited=0, counts={}, truncated=false, depthLimited=false, errors=0}
    for _,kind in ipairs(kinds) do result.counts[kind]=0 end
    local seen={}
    local frames={{nodes=roots,index=1,depth=0}}
    local examined=0
    while #frames>0 do
        local f=frames[#frames]
        local node=f.nodes[f.index]
        if node==nil then
            table.remove(frames)
        else
            -- Count duplicate references against the work budget as well.
            if examined>=limit then result.truncated=true; break end
            examined+=1
            f.index+=1
            if not seen[node] then
                seen[node]=true
                result.visited+=1
                local ok,kind=pcall(classify,node)
                if not ok then result.errors+=1; kind="other" end
                if type(kind)~="string" or result.counts[kind]==nil then kind="other" end
                result.counts[kind]+=1
                local okChildren,list=pcall(children,node)
                if not okChildren or type(list)~="table" then
                    result.errors+=1
                elseif #list>0 then
                    if f.depth>=maxDepth then result.depthLimited=true
                    else table.insert(frames,{nodes=list,index=1,depth=f.depth+1}) end
                end
            end
        end
    end
    result.examined=examined
    return result
end
function Audit.recommend(result)
    local c=result.counts
    local selected={}
    if c.remote>0 then table.insert(selected,"security"); table.insert(selected,"network") end
    if c.gui>0 then table.insert(selected,"ui"); table.insert(selected,"mobile") end
    if c.part>0 then table.insert(selected,"world"); table.insert(selected,"performance") end
    if c.script+c.localScript+c.module>0 then table.insert(selected,"qa"); table.insert(selected,"studio") end
    return selected
end
function Audit.report(result)
    local lines={"MULTIVERSE / LOCAL INVENTORY","", "Instances visited: "..result.visited,
        "References examined: "..result.examined,"Visit budget reached: "..tostring(result.truncated),
        "Depth limited: "..tostring(result.depthLimited),"Read errors: "..result.errors,"","Observed classes:"}
    for _,kind in ipairs(kinds) do table.insert(lines,"  "..kind..": "..result.counts[kind]) end
    local recommended=Audit.recommend(result)
    table.insert(lines,"")
    table.insert(lines,"Candidate skill factories:")
    table.insert(lines,#recommended>0 and table.concat(recommended,", ") or "None inferred from observed classes.")
    table.insert(lines,"")
    table.insert(lines,"Counts are structural hints, not defects.")
    table.insert(lines,"No names, source, asset IDs or user IDs collected.")
    table.insert(lines,"No performance or security test has been run.")
    if result.truncated or result.depthLimited or result.errors>0 then
        table.insert(lines,"Partial inventory: narrow the selection and retry.")
    end
    return table.concat(lines,"\n")
end
return table.freeze(Audit)
