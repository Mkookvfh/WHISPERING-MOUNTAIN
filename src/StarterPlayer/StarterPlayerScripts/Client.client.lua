local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("MountainSurvivalRemotes")
local stateRemote = remotes:WaitForChild("State")
local notifyRemote = remotes:WaitForChild("Notify")
local actionRemote = remotes:WaitForChild("Action")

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

local function round(instance, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = instance
end

local panel = Instance.new("Frame")
panel.Name = "StatusPanel"
panel.Size = UDim2.fromOffset(245, 166)
panel.Position = UDim2.fromOffset(12, 12)
panel.BackgroundColor3 = Color3.fromRGB(28, 43, 35)
panel.BackgroundTransparency = 0.1
panel.BorderSizePixel = 0
panel.Parent = gui
round(panel, 12)

makeLabel(panel, "Title", "MOUNTAIN SURVIVAL", UDim2.new(1, -20, 0, 26), UDim2.fromOffset(12, 7), 15)

local bars = {}
local function makeBar(name, y, color)
    makeLabel(panel, name .. "Label", name, UDim2.fromOffset(70, 20), UDim2.fromOffset(12, y), 12)
    local back = Instance.new("Frame")
    back.Name = name .. "Back"
    back.Size = UDim2.fromOffset(145, 12)
    back.Position = UDim2.fromOffset(88, y + 3)
    back.BackgroundColor3 = Color3.fromRGB(65, 72, 65)
    back.BorderSizePixel = 0
    back.Parent = panel
    round(back, 8)

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = color
    fill.BorderSizePixel = 0
    fill.Parent = back
    round(fill, 8)
    bars[name] = fill
end

makeBar("Hunger", 40, Color3.fromRGB(226, 174, 83))
makeBar("Thirst", 67, Color3.fromRGB(85, 174, 220))
makeBar("Energy", 94, Color3.fromRGB(111, 198, 124))

local resources = makeLabel(panel, "Resources", "Wood 0  |  Stone 0", UDim2.new(1, -20, 0, 20), UDim2.fromOffset(12, 124), 11)
local berriesLabel = makeLabel(panel, "Berries", "Berries: 0", UDim2.new(1, -20, 0, 18), UDim2.fromOffset(12, 143), 11)

local clock = makeLabel(gui, "Clock", "Mountain Valley  •  08:00",
    UDim2.fromOffset(220, 30), UDim2.new(1, -234, 0, 18), 14)
clock.TextXAlignment = Enum.TextXAlignment.Right

local inventoryButton = Instance.new("TextButton")
inventoryButton.Name = "InventoryButton"
inventoryButton.Size = UDim2.fromOffset(118, 42)
inventoryButton.Position = UDim2.new(1, -132, 1, -62)
inventoryButton.BackgroundColor3 = Color3.fromRGB(43, 76, 58)
inventoryButton.TextColor3 = Color3.fromRGB(255, 255, 245)
inventoryButton.Font = Enum.Font.GothamBold
inventoryButton.TextSize = 14
inventoryButton.Text = "INVENTORY"
inventoryButton.Parent = gui
round(inventoryButton, 10)

local inventoryPanel = Instance.new("Frame")
inventoryPanel.Name = "InventoryPanel"
inventoryPanel.Size = UDim2.fromOffset(300, 340)
inventoryPanel.Position = UDim2.new(0.5, -150, 0.5, -170)
inventoryPanel.BackgroundColor3 = Color3.fromRGB(30, 46, 38)
inventoryPanel.BorderSizePixel = 0
inventoryPanel.Visible = false
inventoryPanel.Parent = gui
round(inventoryPanel, 14)

makeLabel(inventoryPanel, "InventoryTitle", "BACKPACK", UDim2.new(1, -50, 0, 30), UDim2.fromOffset(14, 10), 18)

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.Position = UDim2.new(1, -40, 0, 8)
closeButton.BackgroundColor3 = Color3.fromRGB(92, 75, 62)
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Text = "X"
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = inventoryPanel
round(closeButton, 8)

local inventoryText = makeLabel(inventoryPanel, "InventoryItems", "Wood: 0\nStone: 0\nBerries: 0",
    UDim2.new(1, -28, 0, 185), UDim2.fromOffset(14, 48), 11)

local eatButton = Instance.new("TextButton")
eatButton.Name = "EatBerriesButton"
eatButton.Size = UDim2.new(1, -28, 0, 42)
eatButton.Position = UDim2.fromOffset(14, 245)
eatButton.BackgroundColor3 = Color3.fromRGB(126, 91, 51)
eatButton.TextColor3 = Color3.fromRGB(255, 255, 245)
eatButton.Text = "EAT BERRIES"
eatButton.Font = Enum.Font.GothamBold
eatButton.TextSize = 14
eatButton.Parent = inventoryPanel
round(eatButton, 9)


local cookedMealButton = Instance.new("TextButton")
cookedMealButton.Name = "EatCookedMealButton"
cookedMealButton.Size = UDim2.new(1, -28, 0, 38)
cookedMealButton.Position = UDim2.fromOffset(14, 292)
cookedMealButton.BackgroundColor3 = Color3.fromRGB(74, 112, 86)
cookedMealButton.TextColor3 = Color3.fromRGB(255, 255, 245)
cookedMealButton.Text = "EAT COOKED MEAL"
cookedMealButton.Font = Enum.Font.GothamBold
cookedMealButton.TextSize = 13
cookedMealButton.Parent = inventoryPanel
round(cookedMealButton, 9)

local toast = makeLabel(gui, "Toast", "", UDim2.fromOffset(300, 38),
    UDim2.new(0.5, -150, 0.72, 0), 16)
toast.TextXAlignment = Enum.TextXAlignment.Center
toast.TextStrokeTransparency = 0.5

local buildButton = Instance.new("TextButton")
buildButton.Name = "BuildCraftButton"
buildButton.Size = UDim2.fromOffset(118, 40)
buildButton.Position = UDim2.new(1, -132, 1, -110)
buildButton.BackgroundColor3 = Color3.fromRGB(105, 83, 55)
buildButton.TextColor3 = Color3.fromRGB(255, 255, 245)
buildButton.Font = Enum.Font.GothamBold
buildButton.TextSize = 13
buildButton.Text = "BUILD / CRAFT"
buildButton.Parent = gui
round(buildButton, 10)

local buildPanel = Instance.new("Frame")
buildPanel.Name = "BuildCraftPanel"
buildPanel.Size = UDim2.fromOffset(286, 390)
buildPanel.Position = UDim2.new(0.5, -143, 0.5, -195)
buildPanel.BackgroundColor3 = Color3.fromRGB(30, 46, 38)
buildPanel.BorderSizePixel = 0
buildPanel.Visible = false
buildPanel.Parent = gui
round(buildPanel, 14)

makeLabel(buildPanel, "BuildCraftTitle", "CABIN WORKSHOP", UDim2.new(1, -50, 0, 30), UDim2.fromOffset(14, 10), 17)

local buildClose = Instance.new("TextButton")
buildClose.Size = UDim2.fromOffset(30, 30)
buildClose.Position = UDim2.new(1, -40, 0, 8)
buildClose.BackgroundColor3 = Color3.fromRGB(92, 75, 62)
buildClose.TextColor3 = Color3.new(1, 1, 1)
buildClose.Text = "X"
buildClose.Font = Enum.Font.GothamBold
buildClose.Parent = buildPanel
round(buildClose, 8)

local buildActions = {
    { "BuildFloor", "BUILD FLOOR  •  6 WOOD" },
    { "BuildWall", "BUILD WALL  •  8 WOOD" },
    { "BuildRoof", "BUILD ROOF  •  7 WOOD + 2 STONE" },
    { "CraftCampfire", "CRAFT CAMPFIRE  •  5 WOOD + 3 STONE" },
    { "CraftWorkbench", "CRAFT WORKBENCH  •  8 WOOD" },
    { "CraftChair", "CRAFT CHAIR  •  4 WOOD" },
    { "CraftTable", "CRAFT TABLE  •  6 WOOD" },
    { "CraftLantern", "CRAFT LANTERN  •  3 WOOD + 1 STONE" },
}

for index, entry in ipairs(buildActions) do
    local button = Instance.new("TextButton")
    button.Name = entry[1] .. "Button"
    button.Size = UDim2.new(1, -24, 0, 34)
    button.Position = UDim2.fromOffset(12, 48 + (index - 1) * 39)
    button.BackgroundColor3 = Color3.fromRGB(75, 104, 77)
    button.TextColor3 = Color3.fromRGB(255, 255, 245)
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 11
    button.Text = entry[2]
    button.Parent = buildPanel
    round(button, 8)
    button.Activated:Connect(function()
        actionRemote:FireServer(entry[1])
    end)
end

buildButton.Activated:Connect(function()
    buildPanel.Visible = not buildPanel.Visible
end)

buildClose.Activated:Connect(function()
    buildPanel.Visible = false
end)

local latestState = nil
local function updateInventory(state)
    local inventory = state.Inventory or {}
    local wood = inventory.Wood or 0
    local stone = inventory.Stone or 0
    local berries = inventory.Berries or 0
    resources.Text = string.format("Wood %d  |  Stone %d", wood, stone)
    berriesLabel.Text = string.format("Berries: %d", berries)
    inventoryText.Text = string.format("Coins: %d\\nWood: %d  Stone: %d\\nBerries: %d\\nCarrot seeds: %d  Potato seeds: %d\\nCarrots: %d  Potatoes: %d\\nTrout: %d  Perch: %d  Salmon: %d\\nCooked Meals: %d", state.Currency or 0, wood, stone, berries, inventory.CarrotSeed or 0, inventory.PotatoSeed or 0, inventory.Carrot or 0, inventory.Potato or 0, inventory.Trout or 0, inventory.Perch or 0, inventory.Salmon or 0, inventory.CookedMeal or 0)
    eatButton.Active = berries > 0
    eatButton.AutoButtonColor = berries > 0
    eatButton.BackgroundTransparency = berries > 0 and 0 or 0.45
    cookedMealButton.Active = (inventory.CookedMeal or 0) > 0
    cookedMealButton.AutoButtonColor = cookedMealButton.Active
    cookedMealButton.BackgroundTransparency = cookedMealButton.Active and 0 or 0.45
end

stateRemote.OnClientEvent:Connect(function(state)
    latestState = state
    for name, fill in pairs(bars) do
        local value = math.clamp(tonumber(state[name]) or 0, 0, 100)
        fill.Size = UDim2.fromScale(value / 100, 1)
    end
    updateInventory(state)
end)

inventoryButton.Activated:Connect(function()
    inventoryPanel.Visible = not inventoryPanel.Visible
end)

closeButton.Activated:Connect(function()
    inventoryPanel.Visible = false
end)

eatButton.Activated:Connect(function()
    actionRemote:FireServer("EatBerries")
end)

cookedMealButton.Activated:Connect(function()
    actionRemote:FireServer("EatCookedMeal")
end)

local toastToken = 0
notifyRemote.OnClientEvent:Connect(function(message)
    toastToken += 1
    local thisToken = toastToken
    toast.Text = tostring(message)
    task.delay(2.5, function()
        if toast.Parent and toastToken == thisToken then
            toast.Text = ""
        end
    end)
end)

task.spawn(function()
    while gui.Parent do
        local timeValue = Lighting.ClockTime
        local hour = math.floor(timeValue)
        local minute = math.floor((timeValue - hour) * 60)
        clock.Text = string.format("Mountain Valley  •  %02d:%02d", hour, minute)
        task.wait(1)
    end
end)

-- Roblox's default PlayerModule supplies thumbstick and jump controls on mobile.
