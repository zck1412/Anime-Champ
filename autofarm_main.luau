-- Zck Hub | Anime Champions X — Key System Transition Notice
-- Public keyless access has been disabled. Clean source remains in private storage.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

do
	local env = (getgenv and getgenv()) or _G
	if type(env.__ACX_SHUTDOWN) == "function" then
		pcall(env.__ACX_SHUTDOWN)
	end
end

warn("[Zck Hub] This keyless script version has been disabled. Zck Hub is transitioning to a Key System — check Discord for the updated loader.")

pcall(function()
	StarterGui:SetCore("SendNotification", {
		Title = "Zck Hub | Key System Update",
		Text = "This keyless version is disabled. Join Discord for the new loader & key.",
		Duration = 10,
	})
end)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer and LocalPlayer:WaitForChild("PlayerGui")
local parentGui = PlayerGui
do
	local okCG, cg = pcall(function() return game:GetService("CoreGui") end)
	if okCG and cg then parentGui = cg end
end

local old = parentGui and parentGui:FindFirstChild("ZckHubNoticeUI")
if old then old:Destroy() end
if PlayerGui then
	local oldPg = PlayerGui:FindFirstChild("ZckHubNoticeUI")
	if oldPg then oldPg:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name = "ZckHubNoticeUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not pcall(function() gui.Parent = parentGui end) or not gui.Parent then
	if PlayerGui then gui.Parent = PlayerGui end
end

local card = Instance.new("Frame", gui)
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(420, 190)
card.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
card.BackgroundTransparency = 0.12
card.BorderSizePixel = 0

local corner = Instance.new("UICorner", card)
corner.CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke", card)
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Transparency = 0.82
stroke.Thickness = 1

local title = Instance.new("TextLabel", card)
title.Position = UDim2.fromOffset(18, 16)
title.Size = UDim2.new(1, -36, 0, 26)
title.BackgroundTransparency = 1
title.Text = "Zck Hub | Key System Transition"
title.TextColor3 = Color3.fromRGB(244, 246, 252)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left

local body = Instance.new("TextLabel", card)
body.Position = UDim2.fromOffset(18, 50)
body.Size = UDim2.new(1, -36, 0, 82)
body.BackgroundTransparency = 1
body.TextWrapped = true
body.Text = "This keyless script version has been disabled.\n\nZck Hub is moving to a Key System (still 100% Free with a quick key, or Keyless via Discord). Please check our Discord server for the updated loader!"
body.TextColor3 = Color3.fromRGB(185, 195, 215)
body.Font = Enum.Font.Gotham
body.TextSize = 13
body.TextXAlignment = Enum.TextXAlignment.Left
body.TextYAlignment = Enum.TextYAlignment.Top

local closeBtn = Instance.new("TextButton", card)
closeBtn.Position = UDim2.new(1, -110, 1, -44)
closeBtn.Size = UDim2.fromOffset(92, 30)
closeBtn.BackgroundColor3 = Color3.fromRGB(10, 132, 255)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "Close"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
local btnCorner = Instance.new("UICorner", closeBtn)
btnCorner.CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
end)
