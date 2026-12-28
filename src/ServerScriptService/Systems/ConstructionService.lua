local ConstructionService = {}

local PIECES = {
    BuildFloor = { Name = "CabinFloorExtension", Cost = { Wood = 6 }, Size = Vector3.new(12, 1, 12), Offset = Vector3.new(0, 0.5, 0), Color = Color3.fromRGB(112, 78, 49), Material = Enum.Material.WoodPlanks },
    BuildWall = { Name = "CabinWall", Cost = { Wood = 8 }, Size = Vector3.new(12, 9, 1), Offset = Vector3.new(0, 5, -6), Color = Color3.fromRGB(130, 88, 55), Material = Enum.Material.WoodPlanks },
    BuildRoof = { Name = "CabinRoofExtension", Cost = { Wood = 7, Stone = 2 }, Size = Vector3.new(14, 1, 14), Offset = Vector3.new(0, 10, 0), Color = Color3.fromRGB(69, 57, 48), Material = Enum.Material.WoodPlanks },
}

local RECIPES = {
    CraftCampfire = { Name = "Campfire", Cost = { Wood = 5, Stone = 3 }, Size = Vector3.new(4, 1, 4), Color = Color3.fromRGB(93, 83, 75), Material = Enum.Material.Slate },
    CraftWorkbench = { Name = "Workbench", Cost = { Wood = 8 }, Size = Vector3.new(5, 3, 2), Color = Color3.fromRGB(125, 86, 51), Material = Enum.Material.Wood },
    CraftChair = { Name = "WoodenChair", Cost = { Wood = 4 }, Size = Vector3.new(2, 3, 2), Color = Color3.fromRGB(145, 98, 58), Material = Enum.Material.Wood },
}

local function getFolder(parent, name)
    local folder = parent:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
    end
    return folder
end

local function canBuildHere(player, center)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    return root ~= nil and (root.Position - center).Magnitude <= 90
end

function ConstructionService.Init(world, survivalService, notifyRemote)
    local placed = getFolder(world, "PlayerConstructions")
    local playerCounts = {}

    local function notify(player, message)
        notifyRemote:FireClient(player, message)
    end

    local function getPlotCenter(player)
        local slot = player.UserId % 8
        local column = slot % 4
        local row = math.floor(slot / 4)
        return Vector3.new((column - 1.5) * 48, 0, 105 + row * 52)
    end

    local function placeObject(player, key, definition, isCraft)
        local profile = survivalService.GetProfile(player)
        if not profile then return false, "Player data is still loading." end
        local center = getPlotCenter(player)
        if not canBuildHere(player, center) then
            return false, "Move closer to your cabin building area."
        end

        local countKey = tostring(player.UserId) .. (isCraft and "_craft" or "_build")
        playerCounts[countKey] = playerCounts[countKey] or 0
        if playerCounts[countKey] >= 12 then
            return false, "This area is full. You can place up to 12 pieces."
        end

        local success = survivalService.SpendResources(player, definition.Cost)
        if not success then
            return false, "Not enough materials for " .. definition.Name .. "."
        end

        playerCounts[countKey] += 1
        local index = playerCounts[countKey] - 1
        local angle = (index % 6) * math.rad(60)
        local radius = isCraft and 13 or 0
        local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
        local basePosition = center + offset
        local part = Instance.new("Part")
        part.Name = definition.Name
        part.Size = definition.Size
        part.Position = basePosition + (definition.Offset or Vector3.new(0, definition.Size.Y / 2, 0))
        part.Anchored = true
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.Color = definition.Color
        part.Material = definition.Material
        part:SetAttribute("OwnerUserId", player.UserId)
        part:SetAttribute("BuildType", key)
        part.Parent = placed
        return true, definition.Name .. " placed."
    end

    function ConstructionService.HandleAction(player, action)
        local definition = PIECES[action] or RECIPES[action]
        if not definition then return false, "Unknown construction action." end
        return placeObject(player, action, definition, RECIPES[action] ~= nil)
    end
end

return ConstructionService
