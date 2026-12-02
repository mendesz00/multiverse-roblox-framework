-- Local, read-only Studio plugin. No network, source access or DataModel writes.
local Audit=require(script.Audit)
local Catalog=require(script.Catalog)
local Selection=game:GetService("Selection")
local RunService=game:GetService("RunService")
local toolbar=plugin:CreateToolbar("Multiverse")
local toggle=toolbar:CreateButton("Multiverse Inspector","Open read-only project inspector","","Inspector")
local info=DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,410,600,320,420)
local widget=plugin:CreateDockWidgetPluginGuiAsync("MultiverseInspector_v1",info)
widget.Title="Multiverse | Studio Inspector"
local connections={}
local function connect(signal,callback)
    local c=signal:Connect(callback)
    table.insert(connections,c)
    return c
end

local bg=Color3.fromRGB(25,30,40)
local panel=Color3.fromRGB(35,44,57)
local ink=Color3.fromRGB(232,239,247)
local muted=Color3.fromRGB(163,182,198)
local accent=Color3.fromRGB(24,119,128)
local root=Instance.new("Frame")
root.Size=UDim2.fromScale(1,1); root.BackgroundColor3=bg; root.BorderSizePixel=0; root.Parent=widget
local function label(text,y,h,size,color)
    local l=Instance.new("TextLabel")
    l.Position=UDim2.new(0,12,0,y); l.Size=UDim2.new(1,-24,0,h)
    l.Text=text; l.Font=Enum.Font.Gotham; l.TextSize=size; l.TextColor3=color
    l.BackgroundTransparency=1; l.TextWrapped=true; l.TextXAlignment=Enum.TextXAlignment.Left
    l.Parent=root
    return l
end
label("MULTIVERSE  /  INSPECTOR",10,26,18,ink)
label("Read-only · local · no source access",39,23,13,muted)
local function button(text,x,y,width,color)
    local b=Instance.new("TextButton")
    b.Position=UDim2.new(x,6,0,y); b.Size=UDim2.new(width,-12,0,36)
    b.BackgroundColor3=color; b.BorderSizePixel=0; b.Text=text
    b.TextSize=13; b.Font=Enum.Font.GothamMedium; b.TextColor3=ink
    b.Parent=root
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=b
    return b
end
local project=button("Scan project",0,70,0.5,accent)
local selected=button("Scan selection",0.5,70,0.5,accent)
local catalog=button("Catalog",0,112,0.5,panel)
local guide=button("Help / privacy",0.5,112,0.5,panel)
local status=label("Ready. Choose a view.",152,32,12,muted)
local scroll=Instance.new("ScrollingFrame")
scroll.Position=UDim2.new(0,12,0,190); scroll.Size=UDim2.new(1,-24,1,-202)
scroll.BackgroundColor3=panel; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=6
scroll.CanvasSize=UDim2.fromOffset(0,0); scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.ScrollingDirection=Enum.ScrollingDirection.Y; scroll.Parent=root
local report=Instance.new("TextBox")
report.Size=UDim2.new(1,-20,0,0); report.Position=UDim2.fromOffset(10,10)
report.AutomaticSize=Enum.AutomaticSize.Y
report.Font=Enum.Font.Code; report.TextSize=14; report.TextColor3=ink
report.TextXAlignment=Enum.TextXAlignment.Left; report.TextYAlignment=Enum.TextYAlignment.Top
report.TextWrapped=true; report.MultiLine=true; report.TextEditable=false; report.ClearTextOnFocus=false
report.BackgroundTransparency=1; report.Parent=scroll
local busy=false
local alive=true
local function show(text,message)
    report.Text=text
    status.Text=message
    scroll.CanvasPosition=Vector2.zero
end
local function kind(node)
    if node:IsA("ModuleScript") then return "module" end
    if node:IsA("LocalScript") then return "localScript" end
    if node:IsA("Script") then return "script" end
    if node:IsA("BasePart") then return "part" end
    if node:IsA("RemoteEvent") or node:IsA("RemoteFunction") or node:IsA("UnreliableRemoteEvent") then return "remote" end
    if node:IsA("GuiObject") or node:IsA("LayerCollector") then return "gui" end
    return "other"
end
local services={"Workspace","ServerScriptService","ReplicatedStorage","ServerStorage","StarterGui","StarterPack","StarterPlayer","Lighting","SoundService"}
local function scan(onlySelection)
    if busy or not alive then return end
    if RunService:IsRunning() then show("Stop Play before scanning. No live session scan was performed.","Blocked: running simulation"); return end
    local roots={}
    if onlySelection then roots=Selection:Get()
    else
        for _,class in ipairs(services) do
            local service=game:FindFirstChildOfClass(class)
            if service then table.insert(roots,service) end
        end
    end
    if #roots==0 then show("No objects in scope.","Nothing to scan"); return end
    busy=true
    local ok,result=pcall(Audit.scan,roots,function(node) return node:GetChildren() end,kind,5000,48)
    busy=false
    if not alive then return end
    if ok then show(Audit.report(result),onlySelection and "Selection inventory complete" or "Project inventory complete")
    else show("Scan failed safely. Narrow the selection and retry.","Blocked: inventory error") end
end
local function catalogView()
    local lines={"FRAMEWORK MODULES ("..#Catalog.modules..")",""}
    for _,name in ipairs(Catalog.modules) do table.insert(lines,"• "..name) end
    table.insert(lines,""); table.insert(lines,"ADAPTIVE SKILL FACTORIES ("..#Catalog.factories..")")
    for _,entry in ipairs(Catalog.factories) do table.insert(lines,entry.id.." — "..entry.title) end
    table.insert(lines,""); table.insert(lines,"PROJECT PRESETS")
    for _,name in ipairs(Catalog.presets) do table.insert(lines,"• "..name) end
    table.insert(lines,""); table.insert(lines,"Catalog only. Install or generate outside Studio after review.")
    show(table.concat(lines,"\n"),"Offline product catalog")
end
local function help()
    show("LOCAL INSPECTOR 0.1\n\nScan selected instances or existing project services in edit mode. Traversal stops after 5,000 references or depth 48. GetChildren may allocate a complete sibling list; scan a narrow selection for very large places.\n\nThe report contains only class counts and candidate skill IDs. It does not read script source, names, credentials, IDs or assets. It does not upload, save, publish, install or modify the place.\n\nSelect and copy report text if your Studio version supports it. Review the result before sharing.\n\nThe catalog is static. Use the external Skill Forge and Project Forge CLI to generate reviewed files.\n\nSource: github.com/mendesz00/multiverse-roblox-framework","Help and privacy")
end
connect(project.Activated,function() scan(false) end)
connect(selected.Activated,function() scan(true) end)
connect(catalog.Activated,catalogView)
connect(guide.Activated,help)
connect(toggle.Click,function() widget.Enabled=not widget.Enabled end)
connect(widget:GetPropertyChangedSignal("Enabled"),function() toggle:SetActive(widget.Enabled) end)
connect(plugin.Unloading,function()
    alive=false
    for _,c in ipairs(connections) do c:Disconnect() end
    widget:Destroy()
end)
toggle:SetActive(widget.Enabled)
help()
