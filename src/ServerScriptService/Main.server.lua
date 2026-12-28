local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Systems = script.Parent:WaitForChild("Systems")
local WorldGenerator = require(Systems:WaitForChild("WorldGenerator"))
local SurvivalService = require(Systems:WaitForChild("SurvivalService"))
local ResourceService = require(Systems:WaitForChild("ResourceService"))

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

local world = WorldGenerator.Generate()
SurvivalService.Init(stateRemote)
ResourceService.Init(world.Resources, SurvivalService, notifyRemote)

print("[MountainSurvival] Prototype 0.1.0 initialized.")