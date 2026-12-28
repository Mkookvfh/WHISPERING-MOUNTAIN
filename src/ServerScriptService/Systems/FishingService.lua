local FishingService = {}

local fishTypes = {
    { Name = "Trout", Weight = 55 },
    { Name = "Perch", Weight = 30 },
    { Name = "Salmon", Weight = 15 },
}

local lastCast = {}

local function chooseFish()
    local roll = math.random(1, 100)
    local total = 0
    for _, fish in ipairs(fishTypes) do
        total += fish.Weight
        if roll <= total then return fish.Name end
    end
    return "Trout"
end

function FishingService.Init(world, survivalService, notifyRemote)
    local spot = Instance.new("Part")
    spot.Name = "FishingSpot"
    spot.Size = Vector3.new(8, 1, 8)
    spot.Position = Vector3.new(72, 0.8, -35)
    spot.Anchored = true
    spot.CanCollide = false
    spot.Transparency = 0.65
    spot.Material = Enum.Material.Neon
    spot.Color = Color3.fromRGB(90, 190, 220)
    spot.Parent = world

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "FishingPrompt"
    prompt.ActionText = "Cast line"
    prompt.ObjectText = "Quiet River Fishing Spot"
    prompt.HoldDuration = 1.2
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = spot

    prompt.Triggered:Connect(function(player)
        local now = os.clock()
        if now - (lastCast[player] or 0) < 5 then
            notifyRemote:FireClient(player, "Take a short break before fishing again.")
            return
        end
        lastCast[player] = now

        task.wait(2)
        if not player.Parent then return end
        local fishName = chooseFish()
        if survivalService.AddResource(player, fishName, 1) then
            notifyRemote:FireClient(player, "You caught a " .. fishName .. "!")
        else
            notifyRemote:FireClient(player, "Your fish inventory is full.")
        end
    end)

    game:GetService("Players").PlayerRemoving:Connect(function(player)
        lastCast[player] = nil
    end)
end

return FishingService
