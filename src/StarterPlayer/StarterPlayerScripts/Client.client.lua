local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("MountainSurvivalRemotes")
local stateRemote = remotes:WaitForChild("State")
local notifyRemote = remotes:WaitForChild("Notify")

local gui = Instance.new("ScreenGui")
gui.Name = "MountainSurvivalHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local function makeLabel(parent, name, text, size, position, textSize)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(245, 242, 225)
    label.TextSize = textSize or 16
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local panel = Instance.new("Frame")
panel.Name = "StatusPanel"
panel.Size = UDim2.fromOffset(230, 150)
panel.Position = UDim2.fromOffset(14, 14)
panel.BackgroundColor3 = Color3.fromRGB(28, 43, 35)
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

makeLabel(panel, "Title", "MOUNTAIN SURVIVAL", UDim2.new(1, -20, 0, 26), UDim2.fromOffset(12, 7), 15)

local bars = {}
local function makeBar(name, y, color)
    local title = makeLabel(panel, name .. "Label", name, UDim2.fromOffset(70, 20), UDim2.fromOffset(12, y), 12)
    local back = Instance.new("Frame")
    back.Name = name .. "Back"
    back.Size = UDim2.fromOffset(130, 12)
    back.Position = UDim2.fromOffset(88, y + 3)
    back.BackgroundColor3 = Color3.fromRGB(65, 72, 65)
    back.BorderSizePixel = 0
    back.Parent = panel
    Instance.new("UICorner", back).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = color
    fill.BorderSizePixel = 0
    fill.Parent = back
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    bars[name] = fill
end

makeBar("Hunger", 40, Color3.fromRGB(226, 174, 83))
makeBar("Thirst", 67, Color3.fromRGB(85, 174, 220))
makeBar("Energy", 94, Color3.fromRGB(111, 198, 124))

local resources = makeLabel(panel, "Resources", "Wood 0  |  Stone 0  |  Berries 0",
    UDim2.new(1, -20, 0, 22), UDim2.fromOffset(12, 122), 11)

local clock = makeLabel(gui, "Clock", "Mountain Valley  •  08:00",
    UDim2.fromOffset(220, 30), UDim2.new(1, -234, 0, 18), 14)
clock.TextXAlignment = Enum.TextXAlignment.Right

local toast = makeLabel(gui, "Toast", "", UDim2.fromOffset(260, 34),
    UDim2.new(0.5, -130, 0.78, 0), 18)
toast.TextXAlignment = Enum.TextXAlignment.Center
toast.TextStrokeTransparency = 0.5

stateRemote.OnClientEvent:Connect(function(state)
    for name, fill in pairs(bars) do
        local value = math.clamp(tonumber(state[name]) or 0, 0, 100)
        fill.Size = UDim2.fromScale(value / 100, 1)
    end
    resources.Text = string.format("Wood %d  |  Stone %d  |  Berries %d",
        state.Wood or 0, state.Stone or 0, state.Berries or 0)
end)

notifyRemote.OnClientEvent:Connect(function(message)
    toast.Text = tostring(message)
    task.delay(2.2, function()
        if toast.Parent then toast.Text = "" end
    end)
end)

task.spawn(function()
    while gui.Parent do
        local timeText = Lighting.ClockTime
        local hour = math.floor(timeText)
        local minute = math.floor((timeText - hour) * 60)
        clock.Text = string.format("Mountain Valley  •  %02d:%02d", hour, minute)
        task.wait(1)
    end
end)

-- Roblox's default PlayerModule supplies touch movement and jump controls on mobile.
