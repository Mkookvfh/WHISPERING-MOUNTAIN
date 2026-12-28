# MOUNTAIN SURVIVAL

A peaceful 3D mountain wilderness life-simulation game for Roblox.

## Project status

Prototype 0.3.0 — adds server-validated cabin construction and crafting — mountain world blockout, resource gathering, survival needs, inventory UI, berry consumption, fresh-water interaction, cabin rest interaction, day/night lighting and persistent player data scaffolding.

## Technology

- Roblox Luau
- Rojo project format
- Roblox DataStoreService
- Roblox ProximityPrompt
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
  StarterPlayer/StarterPlayerScripts/
    Client.client.lua
default.project.json
```

## Build with Rojo

1. Install Roblox Studio on a supported Windows or macOS computer.
2. Install Rojo.
3. Run `rojo build default.project.json --output MountainSurvival.rbxlx`.
4. Open the generated place file in Roblox Studio.
5. Publish a private test experience and enable Studio API access to test DataStoreService.

## Current prototype interactions

- Move, run and jump using Roblox character controls.
- Approach resource nodes and use the ProximityPrompt to collect wood, stone or berries.
- Open the on-screen Backpack button and eat berries to restore hunger.
- Approach the river's water point and use the Drink prompt to restore thirst.
- Approach the cabin bed and use the Rest prompt to recover energy.
- Observe hunger, thirst, energy, inventory and the in-game clock in the HUD.

## Data safety

- Player data uses a versioned DataStore key.
- Existing 0.1 resource counters are migrated into the 0.2 Inventory table.
- Data is saved with UpdateAsync and periodic autosaves.
- If loading fails, that session is not allowed to overwrite cloud data with defaults.
- Saving must still be verified in a published Roblox test experience with API access enabled.

## Validation

GitHub Actions checks the Rojo manifest and required source files. This is not a substitute for Luau runtime testing in Roblox Studio.

## Roadmap

- 0.1: playable mountain blockout and resource gathering
- 0.2: inventory, berry consumption, drinking and resting
- 0.3: cabin building and crafting (prototype implementation added; Studio playtest pending)
- 0.4: weather, farming, fishing and wildlife
- 0.5: quests, trading and multiplayer ownership
- 0.6: performance, accessibility and save regression tests
