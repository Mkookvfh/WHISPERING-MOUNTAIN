local NPCService = {}

local function makePart(parent, name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.CanCollide = false
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Parent = parent
    return part
end

local function createVillager(world, name, position, shirtColor, role, lines, notifyRemote)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = world

    local body = makePart(model, "Body", Vector3.new(2, 3, 1), position + Vector3.new(0, 2, 0), shirtColor)
    local head = makePart(model, "Head", Vector3.new(1.5, 1.5, 1.5), position + Vector3.new(0, 4.2, 0), Color3.fromRGB(220, 184, 145))
    head.Shape = Enum.PartType.Ball
    makePart(model, "LegLeft", Vector3.new(0.7, 1.5, 0.8), position + Vector3.new(-0.45, 0.75, 0), Color3.fromRGB(75, 78, 68))
    makePart(model, "LegRight", Vector3.new(0.7, 1.5, 0.8), position + Vector3.new(0.45, 0.75, 0), Color3.fromRGB(75, 78, 68))
    model.PrimaryPart = body

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TalkPrompt"
    prompt.ActionText = "Talk"
    prompt.ObjectText = role
    prompt.HoldDuration = 0.35
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = body

    local nextLine = {}
    prompt.Triggered:Connect(function(player)
        local index = (nextLine[player] or 0) % #lines + 1
        nextLine[player] = index
        notifyRemote:FireClient(player, name .. ": " .. lines[index])
    end)

    game:GetService("Players").PlayerRemoving:Connect(function(player)
        nextLine[player] = nil
    end)
end

function NPCService.Init(world, notifyRemote)
    createVillager(world, "MaraTheGardener", Vector3.new(-16, 0, 48),
        Color3.fromRGB(83, 133, 91), "Village Gardener", {
            "Welcome! Plant berries, carrots or potatoes in the garden plots.",
            "Carrot and potato seeds are available from the merchant.",
            "Crops take about a minute and a half to grow. Come back to harvest them!",
        }, notifyRemote)

    createVillager(world, "ErenTheGuide", Vector3.new(16, 0, 48),
        Color3.fromRGB(78, 111, 151), "Mountain Guide", {
            "The river is a peaceful place to fish. Look for the fishing prompt.",
            "Fog can make distant landmarks harder to see. Keep the cabin in mind.",
            "Gather wood and stone before building. Your personal plot is marked in green.",
        }, notifyRemote)
end

return NPCService
