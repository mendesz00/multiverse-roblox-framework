-- Read-only client presentation. No client-authoritative gameplay requests.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="PrototypeHUD"; gui.ResetOnSpawn=false
local label=Instance.new("TextLabel")
label.Size=UDim2.new(0.9,0,0,64); label.Position=UDim2.fromScale(0.05,0.03)
label.BackgroundColor3=Color3.fromRGB(20,27,40); label.BackgroundTransparency=0.15
label.TextColor3=Color3.new(1,1,1); label.TextScaled=true; label.TextWrapped=true
label.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,12); corner.Parent=label
local constraint=Instance.new("UITextSizeConstraint"); constraint.MaxTextSize=22; constraint.Parent=label
local function refresh() label.Text=player:GetAttribute("PrototypeStatus") or "Loading prototype..." end
player:GetAttributeChangedSignal("PrototypeStatus"):Connect(refresh)
refresh()
gui.Parent=player:WaitForChild("PlayerGui")
