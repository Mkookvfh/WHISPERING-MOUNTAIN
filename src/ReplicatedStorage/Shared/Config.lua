local Config = {}

Config.GameName = "MOUNTAIN SURVIVAL"
Config.Version = "0.6.0"
Config.TickSeconds = 5
Config.SaveIntervalSeconds = 60
Config.DayLengthSeconds = 900

Config.Survival = {
    MaxHunger = 100,
    MaxThirst = 100,
    MaxEnergy = 100,
    HungerLossPerTick = 0.35,
    ThirstLossPerTick = 0.65,
    EnergyRecoveryPerTick = 0.25,
    BerryHungerRestore = 22,
    WaterThirstRestore = 30,
    RestEnergyRestore = 35,
}

Config.Inventory = {
    MaxStack = 99,
}

Config.Resources = {
    Wood = { DisplayName = "Wood", Amount = 1 },
    Stone = { DisplayName = "Stone", Amount = 1 },
    Berries = { DisplayName = "Berries", Amount = 1 },
}

return Config