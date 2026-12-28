local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Systems = script.Parent:WaitForChild("Systems")
local WorldGenerator = require(Systems:WaitForChild("WorldGenerator"))
local SurvivalService = require(Systems:WaitForChild("SurvivalService"))
local ResourceService = require(Systems:WaitForChild("ResourceService"))
local InteractionService = require(Systems:WaitForChild("InteractionService"))
local ConstructionService = require(Systems:WaitForChild("ConstructionService"))
local WeatherService = require(Systems:WaitForChild("WeatherService"))
local FarmingService = require(Systems:WaitForChild("FarmingService"))
local WildlifeService = require(Systems:WaitForChild("WildlifeService"))
local FishingService = require(Systems:WaitForChild("FishingService"))
local ShopService = require(Systems:WaitForChild("ShopService"))
local CookingService = require(Systems:WaitForChild("CookingService"))
local QuestService = require(Systems:WaitForChild("QuestService"))
local NPCService = require(Systems:WaitForChild("NPCService"))

local remotes = ReplicatedStorage:FindFirstChild("MountainSurvivalRemotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "MountainSurvivalRemotes"
    remotes.Parent = ReplicatedStorage
end

local function getRemote(name)
    local remote = remotes:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotes
    end
    return remote
end

local stateRemote = getRemote("State")
local notifyRemote = getRemote("Notify")
local actionRemote = getRemote("Action")

local world = WorldGenerator.Generate()
SurvivalService.Init(stateRemote)
ResourceService.Init(world.Resources, SurvivalService, notifyRemote)
InteractionService.Init(world.World, SurvivalService, notifyRemote)
ConstructionService.Init(world.World, SurvivalService, notifyRemote)
WeatherService.Init(notifyRemote)
FarmingService.Init(world.World, SurvivalService, notifyRemote)
WildlifeService.Init(world.World)
FishingService.Init(world.World, SurvivalService, notifyRemote)
ShopService.Init(world.World, SurvivalService, notifyRemote)
CookingService.Init(world.World, SurvivalService, notifyRemote)
QuestService.Init(world.World, SurvivalService, notifyRemote)
NPCService.Init(world.World, notifyRemote)

actionRemote.OnServerEvent:Connect(function(player, action)
    if type(action) ~= "string" then return end
    local success, message = SurvivalService.HandleAction(player, action)
    if not success then
        success, message = ConstructionService.HandleAction(player, action)
    end
    if message then
        notifyRemote:FireClient(player, message)
    end
end)

print("[MountainSurvival] Prototype 0.7.0 initialized.")