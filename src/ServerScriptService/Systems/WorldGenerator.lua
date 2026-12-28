local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local WorldGenerator = {}

local function part(parent, name, size, cframe, color, material)
    local object = Instance.new("Part")
    object.Name = name
    object.Size = size
    object.CFrame = cframe
    object.Anchored = true
    object.TopSurface = Enum.SurfaceType.Smooth
    object.BottomSurface = Enum.SurfaceType.Smooth
    object.Color = color
    object.Material = material or Enum.Material.Grass
    object.Parent = parent
    return object
end

local function makeTree(parent, position, scale)
    scale = scale or 1
    local trunk = part(parent, "PineTrunk", Vector3.new(2, 12, 2) * scale,
        CFrame.new(position + Vector3.new(0, 6 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
        Color3.fromRGB(101, 72, 48), Enum.Material.Wood)
    trunk.Shape = Enum.PartType.Cylinder

    for layer = 1, 3 do
        local foliageSize = (10 - layer * 2) * scale
        local foliage = part(parent, "PineFoliage", Vector3.new(foliageSize, foliageSize, foliageSize),
            CFrame.new(position + Vector3.new(0, (10 + layer * 3) * scale, 0)),
            Color3.fromRGB(36 + layer * 5, 91 + layer * 7, 57 + layer * 3),
            Enum.Material.Grass)
        foliage.Shape = Enum.PartType.Ball
    end
end

local function makeCabin(parent)
    local wood = Color3.fromRGB(119, 78, 48)
    part(parent, "CabinFloor", Vector3.new(24, 1, 20), CFrame.new(0, 3, -18), Color3.fromRGB(95, 67, 45), Enum.Material.WoodPlanks)
    part(parent, "CabinBackWall", Vector3.new(24, 12, 1), CFrame.new(0, 9, -28), wood, Enum.Material.WoodPlanks)
    part(parent, "CabinLeftWall", Vector3.new(1, 12, 20), CFrame.new(-12, 9, -18), wood, Enum.Material.WoodPlanks)
    part(parent, "CabinRightWall", Vector3.new(1, 12, 20), CFrame.new(12, 9, -18), wood, Enum.Material.WoodPlanks)
    part(parent, "CabinFrontLeft", Vector3.new(8, 12, 1), CFrame.new(-8, 9, -8), wood, Enum.Material.WoodPlanks)
    part(parent, "CabinFrontRight", Vector3.new(8, 12, 1), CFrame.new(8, 9, -8), wood, Enum.Material.WoodPlanks)
    local roof = part(parent, "CabinRoof", Vector3.new(27, 1.5, 23), CFrame.new(0, 15, -18), Color3.fromRGB(65, 54, 48), Enum.Material.WoodPlanks)
    roof.CFrame = roof.CFrame * CFrame.Angles(math.rad(-8), 0, 0)
    part(parent, "CabinBed", Vector3.new(7, 2, 4), CFrame.new(-5, 4.5, -22), Color3.fromRGB(185, 160, 125), Enum.Material.Fabric)
end

local function makeResource(parent, name, position, color, material, size)
    local node = part(parent, name, size, CFrame.new(position), color, material)
    node:SetAttribute("ResourceType", name)
    return node
end

function WorldGenerator.Generate()
    local old = Workspace:FindFirstChild("MountainWorld")
    if old then old:Destroy() end

    local world = Instance.new("Folder")
    world.Name = "MountainWorld"
    world.Parent = Workspace

    part(world, "ValleyGround", Vector3.new(420, 8, 420), CFrame.new(0, -4, 0),
        Color3.fromRGB(91, 130, 78), Enum.Material.Grass)

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "MountainSpawn"
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.CFrame = CFrame.new(0, 1, 18)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.AllowTeamChangeOnTouch = false
    spawn.Color = Color3.fromRGB(116, 145, 105)
    spawn.Material = Enum.Material.Grass
    spawn.Parent = world

    local mountainPositions = {
        Vector3.new(-145, 35, -120), Vector3.new(145, 48, -135),
        Vector3.new(-155, 42, 135), Vector3.new(155, 38, 125),
        Vector3.new(0, 62, -190),
    }
    for index, position in ipairs(mountainPositions) do
        local peak = part(world, "MountainSlope" .. index, Vector3.new(145, 100, 145),
            CFrame.new(position), Color3.fromRGB(91, 112, 91), Enum.Material.Rock)
        peak.Shape = Enum.PartType.Ball
    end

    local water = part(world, "MountainRiver", Vector3.new(32, 1, 260),
        CFrame.new(72, 0.2, 20) * CFrame.Angles(0, math.rad(12), 0),
        Color3.fromRGB(75, 166, 196), Enum.Material.Glass)
    water.Transparency = 0.28
    water.CanCollide = false

    local trees = Instance.new("Folder")
    trees.Name = "Trees"
    trees.Parent = world
    for x = -175, 175, 28 do
        for z = -175, 175, 30 do
            local nearCabin = math.abs(x) < 35 and z > -55 and z < 15
            local nearRiver = math.abs(x - 72) < 28
            if not nearCabin and not nearRiver and (math.abs(x) > 95 or math.abs(z) > 80) then
                makeTree(trees, Vector3.new(x, 0, z), 0.75 + ((math.abs(x + z) % 4) * 0.1))
            end
        end
    end

    makeCabin(world)

    local resources = Instance.new("Folder")
    resources.Name = "ResourceNodes"
    resources.Parent = world
    for index = 1, 12 do
        local x = -100 + (index * 17 % 190)
        local z = -95 + (index * 29 % 190)
        makeResource(resources, "Wood", Vector3.new(x, 2, z), Color3.fromRGB(125, 85, 52), Enum.Material.Wood, Vector3.new(4, 2, 3))
    end
    for index = 1, 10 do
        local x = -115 + (index * 23 % 210)
        local z = -105 + (index * 31 % 200)
        local rock = makeResource(resources, "Stone", Vector3.new(x, 2, z), Color3.fromRGB(112, 117, 120), Enum.Material.Slate, Vector3.new(4, 3, 4))
        rock.Shape = Enum.PartType.Ball
    end
    for index = 1, 8 do
        local x = -90 + (index * 19 % 180)
        local z = -90 + (index * 27 % 180)
        local berry = makeResource(resources, "Berries", Vector3.new(x, 2, z), Color3.fromRGB(190, 55, 85), Enum.Material.Neon, Vector3.new(2, 2, 2))
        berry.Shape = Enum.PartType.Ball
    end

    Lighting.ClockTime = 8
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.fromRGB(120, 130, 120)
    Lighting.OutdoorAmbient = Color3.fromRGB(145, 155, 145)
    Lighting.EnvironmentDiffuseScale = 0.45
    Lighting.EnvironmentSpecularScale = 0.35

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmosphere.Density = 0.22
    atmosphere.Offset = 0.15
    atmosphere.Color = Color3.fromRGB(190, 210, 220)
    atmosphere.Decay = Color3.fromRGB(100, 120, 130)
    atmosphere.Parent = Lighting

    task.spawn(function()
        while world.Parent do
            Lighting.ClockTime = (Lighting.ClockTime + 0.025) % 24
            task.wait(1)
        end
    end)

    return { World = world, Resources = resources }
end

return WorldGenerator