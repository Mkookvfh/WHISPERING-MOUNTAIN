local Config = {}

Config.GameName = "MOUNTAIN SURVIVAL"
Config.Version = "0.1.0"
Config.TickSeconds = 5
Config.DayLengthSeconds = 900

Config.Survival = {
    MaxHunger = 100,
    MaxThirst = 100,
    MaxEnergy = 100,
    HungerLossPerTick = 0.35,
    ThirstLossPerTick = 0.65,
    EnergyRecoveryPerTick = 1.5,
}

Config.Resources = {
    Wood = { DisplayName = "Wood", Amount = 2 },
    Stone = { DisplayName = "Stone", Amount = 2 },
    Berries = { DisplayName = "Berries", Amount = 3 },
}

return Config