local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")

local remotes = ReplicatedStorage:WaitForChild("remotes")
local onHit = remotes:WaitForChild("onHit")
local swing = remotes:WaitForChild("swing")
local block = remotes:WaitForChild("block")

local auraEnabled = true
local auraRadius = math.huge
local auraDelay = 0
local autoBlock = true
local walkSpeed = 21

local gui = Instance.new("ScreenGui")
gui.Name = "BAR1S"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 280, 0, 360)
main.Position = UDim2.new(0.02, 0, 0.25, 0)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.fromRGB(80, 80, 255)
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = main

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 70)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 30))
}
gradient.Rotation = 90
gradient.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Text = "BAR1S — CRACKED"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 20
title.Parent = main

local glow = Instance.new("UIStroke")
glow.Thickness = 4
glow.Transparency = 0.6
glow.Color = Color3.fromRGB(100, 150, 255)
glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
glow.Parent = title

local hue = 0
RunService.RenderStepped:Connect(function(dt)
    hue = (hue + dt * 0.2) % 1
    stroke.Color = Color3.fromHSV(hue, 0.8, 1)
end)

local yPos = 60
local function addToggle(name, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.92, 0, 0, 38)
    btn.Position = UDim2.new(0.04, 0, 0, yPos)
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 80) or Color3.fromRGB(170, 30, 30)
    btn.Text = name .. (default and "  ON" or "  OFF")
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 16
    btn.AutoButtonColor = false
    btn.Parent = main
    
    local bc = Instance.new("UICorner", btn)
    bc.CornerRadius = UDim.new(0, 8)
    
    btn.MouseButton1Click:Connect(function()
        default = not default
        btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 80) or Color3.fromRGB(170, 30, 30)
        btn.Text = name .. (default and "  ON" or "  OFF")
        callback(default)
    end)
    yPos += 50
end

local function addSlider(name, min, max, start, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.92, 0, 0, 25)
    label.Position = UDim2.new(0.04, 0, 0, yPos)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. start
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.Gotham
    label.TextSize = 15
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = main
    
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0.92, 0, 0, 14)
    bar.Position = UDim2.new(0.04, 0, 0, yPos + 28)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    bar.Parent = main
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((start - min)/(max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
    fill.Parent = bar
    
    local bc1 = Instance.new("UICorner", bar) bc1.CornerRadius = UDim.new(0,7)
    local bc2 = Instance.new("UICorner", fill) bc2.CornerRadius = UDim.new(0,7)
    
    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    bar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    RunService.RenderStepped:Connect(function()
        if dragging then
            local mouse = plr:GetMouse()
            local rel = math.clamp((mouse.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * rel)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            label.Text = name .. ": " .. (val == 9999 and "∞" or val)
            callback(val == 9999 and math.huge or val)
        end
    end)
    yPos += 70
end

addToggle("Kill Aura", true, function(v) auraEnabled = v end)
addToggle("Auto Block", true, function(v) autoBlock = v end)
addSlider("Radius (studs)", 50, 9999, 9999, function(v) auraRadius = v end)
addSlider("Attack Delay (ms)", 0, 200, 0, function(v) auraDelay = v / 1000 end)
addSlider("Walk Speed", 16, 100, 21, function(v) walkSpeed = v end)

local function getTargets()
    local t = {}
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return t end
    for _, p in Players:GetPlayers() do
        if p ~= plr and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local h = p.Character:FindFirstChild("Humanoid")
            if hrp and h and h.Health > 0 then
                local dist = (root.Position - hrp.Position).Magnitude
                if auraRadius == math.huge or dist <= auraRadius then
                    table.insert(t, p.Character)
                end
            end
        end
    end
    return t
end

task.spawn(function()
    while task.wait(0.08) do
        if autoBlock then block:FireServer(true) end
        if char:FindFirstChild("SpeedValue") then char.SpeedValue.Value = walkSpeed end
    end
end)

RunService.Heartbeat:Connect(function()
    if hum and hum.Parent then hum.WalkSpeed = walkSpeed end
end)

task.spawn(function()
    while true do
        task.wait(auraDelay)
        if auraEnabled and char.Parent then
            local targets = getTargets()
            if #targets > 0 then
                swing:FireServer()
                for _, enemy in targets do
                    local eh = enemy:FindFirstChild("Humanoid")
                    if eh then
                        onHit:FireServer(eh, 9999999999, {}, 0)
                    end
                end
            end
        end
    end
end)