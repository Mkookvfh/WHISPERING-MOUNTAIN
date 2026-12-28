local FarmingService = {}

local GROW_SECONDS = 90
local PLOT_COUNT = 4
local PLOT_ORIGIN = Vector3.new(0, 0, 28)

local function makePrompt(parent, name, actionText, objectText)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = name
    prompt.ActionText = actionText
    prompt.ObjectText = objectText
    prompt.HoldDuration = 0.5
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = parent
    return prompt
end

function FarmingService.Init(world, survivalService, notifyRemote)
    local folder = Instance.new("Folder")
    folder.Name = "MountainGarden"
    folder.Parent = world

    local plots = {}
    for index = 1, PLOT_COUNT do
        local x = ((index - 1) % 2) * 8 - 4
        local z = math.floor((index - 1) / 2) * 8
        local soil = Instance.new("Part")
        soil.Name = "GardenPlot_" .. index
        soil.Size = Vector3.new(5, 0.5, 5)
        soil.Position = PLOT_ORIGIN + Vector3.new(x, 0.25, z)
        soil.Anchored = true
        soil.Material = Enum.Material.Ground
        soil.Color = Color3.fromRGB(91, 65, 43)
        soil.Parent = folder

        local crop = Instance.new("Part")
        crop.Name = "Crop"
        crop.Shape = Enum.PartType.Ball
        crop.Size = Vector3.new(0.5, 0.5, 0.5)
        crop.Position = soil.Position + Vector3.new(0, 0.7, 0)
        crop.Anchored = true
        crop.CanCollide = false
        crop.Material = Enum.Material.Grass
        crop.Color = Color3.fromRGB(93, 160, 76)
        crop.Transparency = 1
        crop.Parent = folder

        plots[index] = { Soil = soil, Crop = crop, State = "Empty", PlantedAt = 0, Watered = false }
    end

    local function notify(player, message)
        if notifyRemote then notifyRemote:FireClient(player, message) end
    end

    local function isNear(player, part)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        return root and (root.Position - part.Position).Magnitude <= 14
    end

    local function updatePlot(plot)
        if plot.State == "Growing" and os.clock() - plot.PlantedAt >= GROW_SECONDS then
            plot.State = "Ready"
            plot.Crop.Transparency = 0
            plot.Crop.Size = Vector3.new(1.8, 2.2, 1.8)
            plot.Crop.Position = plot.Soil.Position + Vector3.new(0, 1.3, 0)
            plot.Crop.Color = Color3.fromRGB(105, 190, 85)
        end
    end

    for index, plot in ipairs(plots) do
        local plantPrompt = makePrompt(plot.Soil, "PlantPrompt", "Plant (3 berries)", "Garden Plot")
        plantPrompt.Triggered:Connect(function(player)
            if not isNear(player, plot.Soil) then return end
            if plot.State ~= "Empty" then notify(player, "This plot is already occupied."); return end
            if not survivalService.SpendResources(player, { Berries = 3 }) then
                notify(player, "You need 3 berries as seeds.")
                return
            end
            plot.State = "Growing"
            plot.PlantedAt = os.clock()
            plot.Crop.Transparency = 0.25
            plot.Crop.Size = Vector3.new(0.7, 0.8, 0.7)
            plot.Crop.Position = plot.Soil.Position + Vector3.new(0, 0.8, 0)
            notify(player, "Seeds planted. Your crop needs time to grow.")
        end)

        local harvestPrompt = makePrompt(plot.Crop, "HarvestPrompt", "Harvest", "Wild Berries")
        harvestPrompt.Triggered:Connect(function(player)
            if not isNear(player, plot.Soil) then return end
            updatePlot(plot)
            if plot.State ~= "Ready" then
                notify(player, "The crop is not ready yet.")
                return
            end
            if survivalService.AddResource(player, "Berries", 6) then
                plot.State = "Empty"
                plot.Crop.Transparency = 1
                plot.Crop.Size = Vector3.new(0.5, 0.5, 0.5)
                notify(player, "Harvested 6 berries.")
            else
                notify(player, "Your berry inventory may be full.")
            end
        end)
    end

    task.spawn(function()
        while folder.Parent do
            for _, plot in ipairs(plots) do updatePlot(plot) end
            task.wait(2)
        end
    end)
end

return FarmingService
