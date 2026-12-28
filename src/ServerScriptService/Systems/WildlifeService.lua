local TweenService = game:GetService("TweenService")

local WildlifeService = {}

local function makeAnimal(parent, name, position, scale, color)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = parent

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Shape = Enum.PartType.Ball
    body.Size = Vector3.new(2.4, 1.5, 1.1) * scale
    body.Position = position + Vector3.new(0, 1.2 * scale, 0)
    body.Anchored = true
    body.CanCollide = false
    body.Color = color
    body.Material = Enum.Material.SmoothPlastic
    body.Parent = model

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Shape = Enum.PartType.Ball
    head.Size = Vector3.new(0.9, 0.9, 0.9) * scale
    head.Position = position + Vector3.new(0, 1.8 * scale, -0.9 * scale)
    head.Anchored = true
    head.CanCollide = false
    head.Color = color
    head.Material = Enum.Material.SmoothPlastic
    head.Parent = model

    for leg = 1, 4 do
        local x = (leg % 2 == 0) and 0.7 or -0.7
        local z = (leg <= 2) and -0.35 or 0.35
        local limb = Instance.new("Part")
        limb.Name = "Leg" .. leg
        limb.Size = Vector3.new(0.22, 0.9, 0.22) * scale
        limb.Position = position + Vector3.new(x * scale, 0.45 * scale, z * scale)
        limb.Anchored = true
        limb.CanCollide = false
        limb.Color = color
        limb.Material = Enum.Material.SmoothPlastic
        limb.Parent = model
    end

    model.PrimaryPart = body
    model:SetAttribute("WildlifeType", name)
    return model
end

function WildlifeService.Init(world)
    local folder = Instance.new("Folder")
    folder.Name = "PeacefulWildlife"
    folder.Parent = world

    local animals = {}
    local palette = {
        { "Deer", Vector3.new(2, 0, -90), 1.35, Color3.fromRGB(151, 104, 65) },
        { "Deer", Vector3.new(-75, 0, 75), 1.25, Color3.fromRGB(165, 119, 76) },
        { "Rabbit", Vector3.new(-45, 0, -65), 0.55, Color3.fromRGB(190, 178, 158) },
        { "Rabbit", Vector3.new(105, 0, 35), 0.55, Color3.fromRGB(175, 166, 150) },
        { "Rabbit", Vector3.new(-115, 0, 15), 0.55, Color3.fromRGB(195, 185, 168) },
    }

    for _, entry in ipairs(palette) do
        table.insert(animals, {
            Model = makeAnimal(folder, entry[1], entry[2], entry[3], entry[4]),
            Origin = entry[2],
            Scale = entry[3],
        })
    end

    task.spawn(function()
        while folder.Parent do
            for _, animal in ipairs(animals) do
                if animal.Model.Parent and animal.Model.PrimaryPart then
                    local angle = math.random() * math.pi * 2
                    local distance = math.random(5, 13)
                    local destination = animal.Origin + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
                    local delta = destination - animal.Origin
                    local duration = math.random(4, 7)
                    local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                    local activeTweens = {}
                    for _, part in ipairs(animal.Model:GetDescendants()) do
                        if part:IsA("BasePart") then
                            local tween = TweenService:Create(part, info, { CFrame = part.CFrame + delta })
                            table.insert(activeTweens, tween)
                            tween:Play()
                        end
                    end
                    task.wait(duration)
                    animal.Origin = destination
                end
            end
            task.wait(math.random(2, 5))
        end
    end)
end

return WildlifeService
