local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local ShopService = {}

local FISH_PRICES = {
    Trout = 6,
    Perch = 10,
    Salmon = 18,
}

local function makePrompt(parent, name, actionText, objectText)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = name
    prompt.ActionText = actionText
    prompt.ObjectText = objectText
    prompt.HoldDuration = 0.6
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = parent
    return prompt
end

function ShopService.Init(world, survivalService, notifyRemote)
    local stall = Instance.new("Part")
    stall.Name = "MountainMerchantStall"
    stall.Size = Vector3.new(8, 5, 4)
    stall.Position = Vector3.new(0, 2.5, 52)
    stall.Anchored = true
    stall.Material = Enum.Material.WoodPlanks
    stall.Color = Color3.fromRGB(133, 91, 56)
    stall.Parent = world

    local sign = Instance.new("Part")
    sign.Name = "MerchantSign"
    sign.Size = Vector3.new(7, 2, 0.3)
    sign.Position = stall.Position + Vector3.new(0, 3.6, -2.2)
    sign.Anchored = true
    sign.CanCollide = false
    sign.Material = Enum.Material.Wood
    sign.Color = Color3.fromRGB(83, 61, 43)
    sign.Parent = world

    local function prompt(name, action, object)
        return makePrompt(stall, name, action, object)
    end

    prompt("SellFishPrompt", "Sell 1 fish", "Mountain Merchant").Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile then return end
        local selected
        for _, fish in ipairs({ "Salmon", "Perch", "Trout" }) do
            if (profile.Inventory[fish] or 0) > 0 then selected = fish; break end
        end
        if not selected then
            notifyRemote:FireClient(player, "You have no fish to sell.")
            return
        end
        if survivalService.SpendResources(player, { [selected] = 1 }) then
            local reward = FISH_PRICES[selected]
            survivalService.AddCurrency(player, reward)
            notifyRemote:FireClient(player, "Sold 1 " .. selected .. " for " .. reward .. " coins.")
        end
    end)

    prompt("BuyBerriesPrompt", "Buy 5 berries • 5 coins", "Mountain Merchant").Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile or (profile.Inventory.Berries or 0) > Config.Inventory.MaxStack - 5 then
            notifyRemote:FireClient(player, "Not enough backpack space.")
            return
        end
        if not survivalService.SpendCurrency(player, 5) then
            notifyRemote:FireClient(player, "You need 5 coins.")
            return
        end
        survivalService.AddResource(player, "Berries", 5)
        notifyRemote:FireClient(player, "Bought 5 berries.")
    end)

    prompt("BuyCarrotSeedPrompt", "Buy 2 carrot seeds • 4 coins", "Mountain Merchant").Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile or (profile.Inventory.CarrotSeed or 0) > Config.Inventory.MaxStack - 2 then
            notifyRemote:FireClient(player, "Not enough backpack space.")
            return
        end
        if not survivalService.SpendCurrency(player, 4) then
            notifyRemote:FireClient(player, "You need 4 coins.")
            return
        end
        if not survivalService.AddResource(player, "CarrotSeed", 2) then
            survivalService.AddCurrency(player, 4)
            notifyRemote:FireClient(player, "Could not add seeds. Coins refunded.")
            return
        end
        notifyRemote:FireClient(player, "Bought 2 carrot seeds.")
    end)

    prompt("BuyPotatoSeedPrompt", "Buy 2 potato seeds • 5 coins", "Mountain Merchant").Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile or (profile.Inventory.PotatoSeed or 0) > Config.Inventory.MaxStack - 2 then
            notifyRemote:FireClient(player, "Not enough backpack space.")
            return
        end
        if not survivalService.SpendCurrency(player, 5) then
            notifyRemote:FireClient(player, "You need 5 coins.")
            return
        end
        if not survivalService.AddResource(player, "PotatoSeed", 2) then
            survivalService.AddCurrency(player, 5)
            notifyRemote:FireClient(player, "Could not add seeds. Coins refunded.")
            return
        end
        notifyRemote:FireClient(player, "Bought 2 potato seeds.")
    end)

    prompt("BuyWoodPrompt", "Buy 5 wood • 8 coins", "Mountain Merchant").Triggered:Connect(function(player)
        local profile = survivalService.GetProfile(player)
        if not profile or (profile.Inventory.Wood or 0) > Config.Inventory.MaxStack - 5 then
            notifyRemote:FireClient(player, "Not enough backpack space.")
            return
        end
        if not survivalService.SpendCurrency(player, 8) then
            notifyRemote:FireClient(player, "You need 8 coins.")
            return
        end
        survivalService.AddResource(player, "Wood", 5)
        notifyRemote:FireClient(player, "Bought 5 wood.")
    end)
end

return ShopService
