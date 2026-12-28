local InteractionService = {}

local function makePrompt(parent, name, actionText, objectText, holdDuration)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = name
    prompt.ActionText = actionText
    prompt.ObjectText = objectText
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = holdDuration or 0.4
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = parent
    return prompt
end

function InteractionService.Init(world, survivalService, notifyRemote)
    local river = world:FindFirstChild("MountainRiver")
    if river then
        local waterPoint = Instance.new("Part")
        waterPoint.Name = "FreshWaterPoint"
        waterPoint.Size = Vector3.new(5, 2, 5)
        waterPoint.CFrame = river.CFrame * CFrame.new(0, 2, -18)
        waterPoint.Anchored = true
        waterPoint.Transparency = 1
        waterPoint.CanCollide = false
        waterPoint.CanTouch = false
        waterPoint.Parent = world

        local prompt = makePrompt(waterPoint, "DrinkWaterPrompt", "Drink", "Fresh Water", 0.7)
        prompt.Triggered:Connect(function(player)
            local success, message = survivalService.DrinkWater(player)
            if notifyRemote and message then
                notifyRemote:FireClient(player, message)
            end
        end)
    end

    local cabin = world:FindFirstChild("CabinBed", true)
    if cabin then
        local prompt = makePrompt(cabin, "RestPrompt", "Rest", "Cabin Bed", 1.0)
        prompt.Triggered:Connect(function(player)
            local success, message = survivalService.Rest(player)
            if notifyRemote and message then
                notifyRemote:FireClient(player, message)
            end
        end)
    end
end

return InteractionService