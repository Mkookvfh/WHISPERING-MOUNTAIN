# MOUNTAIN SURVIVAL

A peaceful 3D mountain wilderness life-simulation game for Roblox.

## Project status

Prototype 0.1.0 — foundational world, third-person Roblox character controls, basic resource gathering, survival HUD, day/night lighting and server-side player data persistence.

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
  StarterPlayer/StarterPlayerScripts/
    Client.client.lua
default.project.json
```

## Build with Rojo

1. Install Roblox Studio on a supported Windows or macOS computer.
2. Install Rojo.
3. Run `rojo build default.project.json --output MountainSurvival.rbxlx`.
4. Open the generated place file in Roblox Studio.
5. Test using Play. For DataStore testing, publish the experience and configure API access carefully.

This repository can be edited from Android using GitHub's web interface, but Roblox Studio itself is not available as a native Android app.

## Current prototype interactions

- Move, run and jump using Roblox character controls.
- Approach resource nodes and use the ProximityPrompt to collect wood, stone or berries.
- Observe hunger, thirst, energy and resource counters in the HUD.
- The world lighting advances through the day.

## Important testing notes

DataStoreService requires a published experience and appropriate Studio API access for reliable testing. Saving is implemented with protected calls, but must be verified in a published Roblox experience. The current procedural map is a lightweight blockout, not final art.

## Roadmap

- 0.1: playable mountain blockout and resource gathering
- 0.2: inventory, food consumption and rest
- 0.3: cabin building and crafting
- 0.4: weather, farming, fishing and wildlife
- 0.5: quests, trading and multiplayer ownership
- 0.6: performance, accessibility and save regression tests
