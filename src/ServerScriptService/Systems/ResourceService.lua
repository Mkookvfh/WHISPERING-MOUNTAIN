local ResourceService = {}

function ResourceService.Init(resourceFolder, survivalService, notifyRemote)
    local collected = {}

    for _, node in ipairs(resourceFolder:GetChildren()) do
        if node:IsA("BasePart") then
            local resourceType = node:GetAttribute("ResourceType")
            local prompt = Instance.new("ProximityPrompt")
            prompt.ActionText = "Collect"
            prompt.ObjectText = resourceType or "Resource"
            prompt.KeyboardKeyCode = Enum.KeyCode.E
            prompt.HoldDuration = 0.5
            prompt.MaxActivationDistance = 12
            prompt.RequiresLineOfSight = false
            prompt.Parent = node

            prompt.Triggered:Connect(function(player)
                if collected[node] or not node.Parent then return end
                if survivalService.AddResource(player, resourceType, 1) then
                    collected[node] = true
                    if notifyRemote then
                        notifyRemote:FireClient(player, "+1 " .. tostring(resourceType))
                    end
                    node:Destroy()
                end
            end)
        end
    end
end

return ResourceService