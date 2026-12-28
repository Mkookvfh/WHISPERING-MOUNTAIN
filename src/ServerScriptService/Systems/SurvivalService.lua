local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SurvivalService = {}

local store = DataStoreService:GetDataStore("MountainSurvival_PlayerData_v1")
local profiles = {}
local stateRemote

local function defaultProfile()
    return {
        Hunger = 100,
        Thirst = 100,
        Energy = 100,
        Wood = 0,
        Stone = 0,
        Berries = 0,
        Currency = 0,
    }
end

local function sendState(player)
    local profile = profiles[player]
    if profile and stateRemote then
        stateRemote:FireClient(player, table.clone(profile))
    end
end

local function loadPlayer(player)
    local profile = defaultProfile()
    local success, data = pcall(function()
        return store:GetAsync("player_" .. player.UserId)
    end)
    if success and type(data) == "table" then
        for key, value in pairs(profile) do
            if type(data[key]) == "number" then
                profile[key] = math.clamp(data[key], 0, key == "Currency" and 1000000 or 9999)
            end
        end
    end
    profiles[player] = profile
    sendState(player)
end

local function savePlayer(player)
    local profile = profiles[player]
    if not profile then return end
    local snapshot = table.clone(profile)
    local success, err = pcall(function()
        store:SetAsync("player_" .. player.UserId, snapshot)
    end)
    if not success then
        warn("[MountainSurvival] Save failed for " .. player.Name .. ": " .. tostring(err))
    end
end

function SurvivalService.Init(remote)
    stateRemote = remote
    Players.PlayerAdded:Connect(loadPlayer)
    Players.PlayerRemoving:Connect(function(player)
        savePlayer(player)
        profiles[player] = nil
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
                profile.Energy = math.min(Config.Survival.MaxEnergy, profile.Energy + Config.Survival.EnergyRecoveryPerTick)
                sendState(player)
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
    if not profile or type(resourceName) ~= "string" then return false end
    local allowed = { Wood = true, Stone = true, Berries = true }
    if not allowed[resourceName] then return false end
    profile[resourceName] = math.min(9999, profile[resourceName] + math.clamp(amount, 1, 10))
    sendState(player)
    return true
end

function SurvivalService.GetProfile(player)
    return profiles[player]
end

return SurvivalService