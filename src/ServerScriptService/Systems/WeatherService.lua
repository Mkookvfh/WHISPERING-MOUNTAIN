local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local WeatherService = {}
local weatherNames = { "Sunny", "Foggy", "Rainy" }
local current = "Sunny"

local settings = {
    Sunny = { ClockTime = 10, Brightness = 2.2, FogEnd = 100000, FogStart = 0, Density = 0.25 },
    Foggy = { ClockTime = 8, Brightness = 1.5, FogEnd = 260, FogStart = 35, Density = 0.48 },
    Rainy = { ClockTime = 15, Brightness = 1.25, FogEnd = 900, FogStart = 0, Density = 0.32 },
}

function WeatherService.Init(notifyRemote)
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if not atmosphere then
        atmosphere = Instance.new("Atmosphere")
        atmosphere.Parent = Lighting
    end

    local function apply(name)
        current = name
        local target = settings[name]
        TweenService:Create(Lighting, TweenInfo.new(8), {
            ClockTime = target.ClockTime,
            Brightness = target.Brightness,
            FogEnd = target.FogEnd,
            FogStart = target.FogStart,
        }):Play()
        TweenService:Create(atmosphere, TweenInfo.new(8), {
            Density = target.Density,
        }):Play()
        Lighting:SetAttribute("MountainWeather", name)
        if notifyRemote then
            notifyRemote:FireAllClients("Weather changed: " .. name)
        end
    end

    apply("Sunny")
    task.spawn(function()
        while true do
            task.wait(150)
            local nextWeather = weatherNames[math.random(1, #weatherNames)]
            apply(nextWeather)
        end
    end)
end

return WeatherService
