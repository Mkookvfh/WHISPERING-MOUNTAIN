local QuestService = {}

local function makePrompt(parent, name, actionText, objectText)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = name
    prompt.ActionText = actionText
    prompt.ObjectText = objectText
    prompt.HoldDuration = 0.8
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = parent
    return prompt
end

local function dailyKey(questId)
    return "daily_" .. os.date("!%Y-%m-%d") .. "_" .. questId
end

function QuestService.Init(world, survivalService, notifyRemote)
    local board = Instance.new("Part")
    board.Name = "VillageQuestBoard"
    board.Size = Vector3.new(5, 4, 0.5)
    board.Position = Vector3.new(-10, 2, 52)
    board.Anchored = true
    board.Material = Enum.Material.WoodPlanks
    board.Color = Color3.fromRGB(112, 78, 49)
    board.Parent = world

    local supplyPrompt = makePrompt(board, "DailySupplyQuest", "Deliver 5 wood + 3 stone", "Daily Village Request")
    supplyPrompt.Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile then return end
        local key = dailyKey("supplies")
        if profile.CompletedQuests[key] then
            notifyRemote:FireClient(player, "You already completed today's supply request.")
            return
        end
        if not survivalService.SpendResources(player, { Wood = 5, Stone = 3 }) then
            notifyRemote:FireClient(player, "Bring 5 wood and 3 stone to the board.")
            return
        end
        profile.CompletedQuests[key] = true
        survivalService.AddCurrency(player, 25)
        notifyRemote:FireClient(player, "Daily supply request complete! +25 coins.")
    end)

    local fishingPrompt = makePrompt(board, "DailyFishingQuest", "Deliver 2 trout", "Daily Fishing Request")
    fishingPrompt.Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile then return end
        local key = dailyKey("fishing")
        if profile.CompletedQuests[key] then
            notifyRemote:FireClient(player, "You already completed today's fishing request.")
            return
        end
        if not survivalService.SpendResources(player, { Trout = 2 }) then
            notifyRemote:FireClient(player, "Bring 2 trout to the board.")
            return
        end
        profile.CompletedQuests[key] = true
        survivalService.AddCurrency(player, 20)
        notifyRemote:FireClient(player, "Daily fishing request complete! +20 coins.")
    end)
end

return QuestService
