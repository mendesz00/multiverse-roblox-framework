-- Interactive, isolated Studio training demo. No persistence, custom remotes or game assets.
local F = require(script.Parent.MultiverseFramework)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function block(name, size, position, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = size
    part.Position = position
    part.Color = color
    part.Parent = workspace
    return part
end

local floor = block("Training floor", Vector3.new(70,1,70), Vector3.new(0,-1,0), Color3.fromRGB(56,65,78))
local spawn = Instance.new("SpawnLocation")
spawn.Anchored = true
spawn.Size = Vector3.new(6,1,6)
spawn.Position = Vector3.new(0,0,10)
spawn.Neutral = true
spawn.Parent = workspace
local target = block("Training construct", Vector3.new(4,6,4), Vector3.new(0,3,0), Color3.fromRGB(64,178,173))
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Strike"
prompt.ObjectText = "Training construct"
prompt.MaxActivationDistance = 10
prompt.RequiresLineOfSight = true
prompt.Parent = target
local sign = Instance.new("BillboardGui")
sign.Size = UDim2.fromOffset(280,100)
sign.StudsOffset = Vector3.new(0,4,0)
sign.AlwaysOnTop = true
sign.Parent = target
local text = Instance.new("TextLabel")
text.Size = UDim2.fromScale(1,1)
text.BackgroundTransparency = 1
text.TextColor3 = Color3.new(1,1,1)
text.TextStrokeTransparency = 0.35
text.TextScaled = true
text.Parent = sign

local limiter = F.RateLimiter.new(4,2)
local cooldown = F.Cooldown.new(0.8)
local step = F.FixedStep.new(0.1,5)
local health, phase, respawnAt = 100, F.PhaseTracker.new({0.75,0.25}), nil
local inventories = {}
local function reset()
    health = 100
    phase = F.PhaseTracker.new({0.75,0.25})
    respawnAt = nil
    prompt.Enabled = true
    target.Color = Color3.fromRGB(64,178,173)
    text.Text = "TRAINING CONSTRUCT\nHP 100 / 100 • Phase 1"
end
reset()

local function prepare(player)
    if inventories[player.UserId] then return end
    inventories[player.UserId] = F.Inventory.new(100)
    player:SetAttribute("TrainingTokens",0)
end
Players.PlayerAdded:Connect(prepare)
for _,player in ipairs(Players:GetPlayers()) do prepare(player) end
Players.PlayerRemoving:Connect(function(player)
    inventories[player.UserId] = nil
    limiter:clear(player.UserId)
    cooldown:clear(player.UserId)
end)

prompt.Triggered:Connect(function(player)
    if player.Parent ~= Players or not inventories[player.UserId] then return end
    if not limiter:allow(player.UserId) or health == 0 then return end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then return end
    local delta = target.Position-root.Position
    if delta.Magnitude > 10 then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    local hit = workspace:Raycast(root.Position,delta,params)
    if hit and hit.Instance ~= target then return end
    if not cooldown:tryAcquire(player.UserId) then return end
    health = F.Combat.apply(health,100,F.Combat.damage(25,0))
    local current = phase:update(health/100)
    text.Text = string.format("TRAINING CONSTRUCT\nHP %d / 100 • Phase %d",health,current)
    if health == 0 then
        prompt.Enabled = false
        target.Color = Color3.fromRGB(105,105,105)
        text.Text = "DEFEATED\nResets in 3 seconds"
        local inventory = inventories[player.UserId]
        if inventory:add("training_token",1) then
            player:SetAttribute("TrainingTokens",inventory:snapshot().training_token)
        end
        respawnAt = step.tick + 30
    end
end)
RunService.Heartbeat:Connect(function(dt)
    step:advance(dt,function(_,tick)
        if respawnAt and tick >= respawnAt then reset() end
    end)
end)
print("[Multiverse] interactive training demo loaded. Approach the construct and use the prompt.")
