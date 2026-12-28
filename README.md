# MOUNTAIN SURVIVAL

A peaceful 3D mountain wilderness life-simulation game for Roblox.

## Current prototype

**Version 0.6.0** — mountain exploration, survival needs, gathering, cabin construction, crafting, changing weather, shared farming plots, peaceful roaming wildlife, river fishing, a merchant stall, cooking and daily village requests.

## Technology

- Roblox Luau
- Rojo project format
- Roblox DataStoreService
- ProximityPrompt interactions
- Roblox default mobile character controls

## Project structure

```
src/
  ReplicatedStorage/Shared/
    Config.lua
    ItemDatabase.lua
  ServerScriptService/
    Main.server.lua
    Systems/
      WorldGenerator.lua
      SurvivalService.lua
      ResourceService.lua
      InteractionService.lua
      ConstructionService.lua
      WeatherService.lua
      FarmingService.lua
      WildlifeService.lua
      FishingService.lua
      ShopService.lua
      CookingService.lua
      QuestService.lua
  StarterPlayer/StarterPlayerScripts/
    Client.client.lua
default.project.json
```

## Current gameplay systems

- Explore a blockout mountain valley with a cabin, river, trees and resource nodes.
- Gather wood, stone and berries using ProximityPrompts.
- Monitor hunger, thirst and energy; eat berries, drink and rest.
- Build basic cabin pieces and craft campfire, workbench and chair prototypes.
- Experience changing sunny, foggy and rainy lighting.
- Plant and harvest berries in shared garden plots.
- Observe simple deer and rabbit wildlife roaming near habitat points.
- Fish at the river and catch Trout, Perch or Salmon.
- Sell fish and buy basic supplies from the mountain merchant.
- Cook a meal using 1 Trout and 2 Berries, then eat it to restore hunger.
- Complete two daily village requests for coin rewards.

## Build with Rojo

1. Install Roblox Studio on a supported Windows or macOS computer.
2. Install Rojo.
3. Run `rojo build default.project.json --output MountainSurvival.rbxlx`.
4. Open the generated place file in Roblox Studio.
5. Publish a private test experience and enable Studio API access to test DataStoreService.

## Data safety and limitations

- Player data uses a versioned DataStore key and periodic autosaves.
- If loading fails, the session is prevented from overwriting cloud data with defaults.
- Daily request claim keys are saved in the existing CompletedQuests profile table and use the UTC date.
- Merchant, cooking and quest interactions are server-side ProximityPrompts.
- This remains a prototype: wildlife is Part-based, fishing is a timed result, shop and quest interactions do not yet have a full dialogue UI, and construction/farming persistence is incomplete.
- Daily claim handling does not yet include cross-server transaction locking.
- GitHub Actions validates the project manifest and required source files; it does not compile Luau or replace Roblox Studio playtesting.

## Roadmap

- 0.1–0.2: mountain world, gathering, survival and inventory
- 0.3: cabin building and crafting
- 0.4: weather and farming
- 0.5: wildlife and fishing
- 0.6: merchant economy, cooking and daily village requests
- Next: furniture placement, improved NPC dialogue, quest progression, expanded cooking and dedicated mobile playtesting
