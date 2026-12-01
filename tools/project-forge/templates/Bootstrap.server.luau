-- Educational prototype. All state is per-player and server-owned.
local Players = game:GetService("Players")
local F = require(script.Parent.MultiverseFramework)
local Rules = require(script.Parent.Rules)
local Config = require(script.Parent.Config)
local limiter = F.RateLimiter.new(6,3)
local cooldown = F.Cooldown.new(0.5)
local states = {}

local function update(player)
    player:SetAttribute("PrototypeStatus",Rules.describe(states[player]))
end
local function prepare(player)
    if states[player] then return end
    states[player]=Rules.new()
    update(player)
end
Players.PlayerAdded:Connect(prepare)
for _,player in ipairs(Players:GetPlayers()) do prepare(player) end
Players.PlayerRemoving:Connect(function(player)
    states[player]=nil
    limiter:clear(player.UserId)
    cooldown:clear(player.UserId)
end)

local stage=Instance.new("Folder")
stage.Name="GeneratedPrototype"
stage.Parent=workspace
local function part(name,size,pos,color)
    local p=Instance.new("Part")
    p.Name=name; p.Size=size; p.Position=pos; p.Color=color; p.Anchored=true; p.Parent=stage
    return p
end
part("Floor",Vector3.new(80,1,50),Vector3.new(0,-1,0),Color3.fromRGB(46,56,72))
local spawn=Instance.new("SpawnLocation")
spawn.Size=Vector3.new(5,1,5); spawn.Position=Vector3.new(0,0,12)
spawn.Anchored=true; spawn.Neutral=true; spawn.Parent=stage

for i,action in ipairs(Config.Actions) do
    local marker=part(action.id,Vector3.new(4,4,4),Vector3.new((i-(#Config.Actions+1)/2)*13,2,0),Color3.fromRGB(62,155,173))
    local prompt=Instance.new("ProximityPrompt")
    prompt.ActionText=action.label
    prompt.ObjectText=Config.Title
    prompt.MaxActivationDistance=10
    prompt.RequiresLineOfSight=true
    prompt.Parent=marker
    prompt.Triggered:Connect(function(player)
        local state=states[player]
        if player.Parent~=Players or not state or not limiter:allow(player.UserId) then return end
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        if not root or not root:IsA("BasePart") or not hum or hum.Health<=0 then return end
        local delta=marker.Position-root.Position
        if delta.Magnitude>10 then return end
        local ray=RaycastParams.new()
        ray.FilterType=Enum.RaycastFilterType.Exclude
        ray.FilterDescendantsInstances={character}
        local hit=workspace:Raycast(root.Position,delta,ray)
        if hit and hit.Instance~=marker then return end
        if not cooldown:tryAcquire(player.UserId) then return end
        Rules.apply(state,action.id)
        update(player)
    end)
end
print("[Project Forge] "..Config.Title.." prototype initialized")
