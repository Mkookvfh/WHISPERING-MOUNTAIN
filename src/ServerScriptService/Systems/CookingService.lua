local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local CookingService = {}

function CookingService.Init(world, survivalService, notifyRemote)
    local hearth = Instance.new("Part")
    hearth.Name = "CabinCookingHearth"
    hearth.Size = Vector3.new(5, 1, 5)
    hearth.Position = Vector3.new(16, 0.5, -18)
    hearth.Anchored = true
    hearth.Material = Enum.Material.Slate
    hearth.Color = Color3.fromRGB(75, 76, 72)
    hearth.Parent = world

    local fire = Instance.new("Fire")
    fire.Size = 3
    fire.Heat = 4
    fire.Parent = hearth

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "CookFishMealPrompt"
    prompt.ActionText = "Cook fish meal"
    prompt.ObjectText = "Cabin Hearth"
    prompt.HoldDuration = 1
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = hearth

    prompt.Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile then return end
        if (profile.Inventory.CookedMeal or 0) >= Config.Inventory.MaxStack then
            notifyRemote:FireClient(player, "Your cooked-meal stack is full.")
            return
        end
        if not survivalService.SpendResources(player, { Trout = 1, Berries = 2 }) then
            notifyRemote:FireClient(player, "Cooking needs 1 trout and 2 berries.")
            return
        end
        if survivalService.AddResource(player, "CookedMeal", 1) then
            notifyRemote:FireClient(player, "Fresh fish meal cooked! Open your backpack to eat it.")
        end
    end)
end

return CookingService
