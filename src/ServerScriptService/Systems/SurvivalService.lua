local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SurvivalService = {}

local store = DataStoreService:GetDataStore("MountainSurvival_PlayerData_v2")
local profiles = {}
local loaded = {}
local lastActionAt = {}
local stateRemote

local function defaultProfile()
    return {
        Hunger = 100,
        Thirst = 100,
        Energy = 100,
        Currency = 0,
        Inventory = {
            Wood = 0,
            Stone = 0,
            Berries = 0,
            Trout = 0,
            Perch = 0,
            Salmon = 0,
            CookedMeal = 0,
            CarrotSeed = 0,
            PotatoSeed = 0,
            Carrot = 0,
            Potato = 0,
        },
        CompletedQuests = {},
        CabinLevel = 1,
    }
end

local function copyProfile(profile)
    local copy = {
        Hunger = profile.Hunger,
        Thirst = profile.Thirst,
        Energy = profile.Energy,
        Currency = profile.Currency,
        CabinLevel = profile.CabinLevel,
        Inventory = {},
        CompletedQuests = {},
    }
    for key, value in pairs(profile.Inventory or {}) do
        copy.Inventory[key] = value
    end
    for key, value in pairs(profile.CompletedQuests or {}) do
        copy.CompletedQuests[key] = value
    end
    return copy
end

local function sendState(player)
    local profile = profiles[player]
    if profile and stateRemote then
        stateRemote:FireClient(player, copyProfile(profile))
    end
end

local function loadPlayer(player)
    local profile = defaultProfile()
    local success, data = pcall(function()
        return store:GetAsync("player_" .. player.UserId)
    end)

    if success then
        if type(data) == "table" then
            for _, key in ipairs({ "Hunger", "Thirst", "Energy" }) do
                if type(data[key]) == "number" then
                    profile[key] = math.clamp(data[key], 0, 100)
                end
            end
            if type(data.Currency) == "number" then
                profile.Currency = math.clamp(data.Currency, 0, 1000000)
            end
            if type(data.CabinLevel) == "number" then
                profile.CabinLevel = math.clamp(math.floor(data.CabinLevel), 1, 10)
            end

            if type(data.Inventory) == "table" then
                for itemName in pairs(profile.Inventory) do
                    local amount = data.Inventory[itemName]
                    if type(amount) == "number" then
                        profile.Inventory[itemName] = math.clamp(math.floor(amount), 0, Config.Inventory.MaxStack)
                    end
                end
            else
                -- Migrate the original 0.1 profile format.
                for itemName in pairs(profile.Inventory) do
                    if type(data[itemName]) == "number" then
                        profile.Inventory[itemName] = math.clamp(math.floor(data[itemName]), 0, Config.Inventory.MaxStack)
                    end
                end
            end

            if type(data.CompletedQuests) == "table" then
                for questId, completed in pairs(data.CompletedQuests) do
                    if type(questId) == "string" and completed == true then
                        profile.CompletedQuests[questId] = true
                    end
                end
            end
        end
        loaded[player] = true
    else
        -- Do not overwrite existing cloud data if loading failed.
        loaded[player] = false
        warn("[MountainSurvival] Load failed for " .. player.Name .. ": " .. tostring(data))
    end

    profiles[player] = profile
    sendState(player)
end

local function savePlayer(player)
    local profile = profiles[player]
    if not profile or not loaded[player] then
        return false
    end

    local snapshot = copyProfile(profile)
    local success, err = pcall(function()
        store:UpdateAsync("player_" .. player.UserId, function()
            return snapshot
        end)
    end)

    if not success then
        warn("[MountainSurvival] Save failed for " .. player.Name .. ": " .. tostring(err))
        return false
    end
    return true
end

local function canUseAction(player)
    local now = os.clock()
    local previous = lastActionAt[player] or 0
    if now - previous < 0.35 then
        return false
    end
    lastActionAt[player] = now
    return true
end

function SurvivalService.Init(remote)
    stateRemote = remote

    Players.PlayerAdded:Connect(function(player)
        task.spawn(loadPlayer, player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        savePlayer(player)
        profiles[player] = nil
        loaded[player] = nil
        lastActionAt[player] = nil
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(loadPlayer, player)
    end

    task.spawn(function()
        while true do
            task.wait(Config.TickSeconds)
            for player, profile in pairs(profiles) do
                profile.Hunger = math.max(0, profile.Hunger - Config.Survival.HungerLossPerTick)
                profile.Thirst = math.max(0, profile.Thirst - Config.Survival.ThirstLossPerTick)
                sendState(player)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(Config.SaveIntervalSeconds)
            for player in pairs(profiles) do
                task.spawn(savePlayer, player)
            end
        end
    end)

    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            savePlayer(player)
        end
    end)
end

function SurvivalService.AddResource(player, resourceName, amount)
    local profile = profiles[player]
    if not profile or not loaded[player] then return false end
    if type(resourceName) ~= "string" or not profile.Inventory[resourceName] then return false end
    if type(amount) ~= "number" then return false end

    local safeAmount = math.clamp(math.floor(amount), 1, 10)
    local current = profile.Inventory[resourceName]
    local nextAmount = math.min(Config.Inventory.MaxStack, current + safeAmount)
    if nextAmount == current then return false end

    profile.Inventory[resourceName] = nextAmount
    sendState(player)
    return true
end

function SurvivalService.SpendResources(player, costs)
    local profile = profiles[player]
    if not profile or not loaded[player] or type(costs) ~= "table" then
        return false
    end

    for itemName, amount in pairs(costs) do
        if type(itemName) ~= "string" or type(amount) ~= "number"
            or amount < 1 or amount % 1 ~= 0
            or type(profile.Inventory[itemName]) ~= "number"
            or profile.Inventory[itemName] < amount then
            return false
        end
    end

    for itemName, amount in pairs(costs) do
        profile.Inventory[itemName] -= amount
    end
    sendState(player)
    return true
end


function SurvivalService.AddCurrency(player, amount)
    local profile = profiles[player]
    if not profile or not loaded[player] or type(amount) ~= "number" then return false end
    local safeAmount = math.clamp(math.floor(amount), 1, 10000)
    profile.Currency = math.clamp(profile.Currency + safeAmount, 0, 1000000)
    sendState(player)
    return true
end

function SurvivalService.SpendCurrency(player, amount)
    local profile = profiles[player]
    if not profile or not loaded[player] or type(amount) ~= "number"
        or amount < 1 or amount % 1 ~= 0 or profile.Currency < amount then
        return false
    end
    profile.Currency -= amount
    sendState(player)
    return true
end

function SurvivalService.ConsumeCookedMeal(player)
    local profile = profiles[player]
    if not profile or not loaded[player] or not canUseAction(player) then
        return false, "Please wait."
    end
    if (profile.Inventory.CookedMeal or 0) < 1 then
        return false, "You have no cooked meals."
    end
    if profile.Hunger >= Config.Survival.MaxHunger then
        return false, "You are not hungry."
    end
    profile.Inventory.CookedMeal -= 1
    profile.Hunger = math.min(Config.Survival.MaxHunger, profile.Hunger + 40)
    sendState(player)
    return true, "You ate a warm fish meal."
end

function SurvivalService.ConsumeBerries(player)
    local profile = profiles[player]
    if not profile or not loaded[player] or not canUseAction(player) then return false, "Please wait." end
    if profile.Inventory.Berries < 1 then return false, "You have no berries." end
    if profile.Hunger >= Config.Survival.MaxHunger then return false, "You are not hungry." end

    profile.Inventory.Berries -= 1
    profile.Hunger = math.min(Config.Survival.MaxHunger, profile.Hunger + Config.Survival.BerryHungerRestore)
    sendState(player)
    return true, "You ate wild berries."
end

function SurvivalService.DrinkWater(player)
    local profile = profiles[player]
    if not profile or not loaded[player] or not canUseAction(player) then return false, "Please wait." end
    if profile.Thirst >= Config.Survival.MaxThirst then return false, "You are not thirsty." end

    profile.Thirst = math.min(Config.Survival.MaxThirst, profile.Thirst + Config.Survival.WaterThirstRestore)
    sendState(player)
    return true, "You drank fresh water."
end

function SurvivalService.Rest(player)
    local profile = profiles[player]
    if not profile or not loaded[player] or not canUseAction(player) then return false, "Please wait." end

    profile.Energy = math.min(Config.Survival.MaxEnergy, profile.Energy + Config.Survival.RestEnergyRestore)
    sendState(player)
    return true, "You rested and recovered energy."
end

function SurvivalService.HandleAction(player, action)
    if action == "EatBerries" then
        return SurvivalService.ConsumeBerries(player)
    elseif action == "EatCookedMeal" then
        return SurvivalService.ConsumeCookedMeal(player)
    end
    return false, "Unknown action."
end

function SurvivalService.GetProfile(player)
    return profiles[player]
end

return SurvivalService