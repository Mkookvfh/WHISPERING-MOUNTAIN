# MOUNTAIN SURVIVAL

A peaceful 3D mountain wilderness life-simulation game for Roblox.

## Current prototype

**Version 0.7.0** — mountain exploration, survival, gathering, cabin construction, weather, wildlife, fishing, merchant, cooking, daily requests, craftable furniture, multiple crops and village resident dialogue.

## Gameplay systems

- Explore a mountain valley with a cabin, river, forest and resource nodes.
- Gather wood, stone and berries; manage hunger, thirst and energy.
- Build cabin pieces and craft campfire, workbench, chair, side table and lantern prototypes.
- Experience sunny, foggy and rainy weather.
- Plant and harvest berries, carrots and potatoes.
- Buy carrot and potato seeds from the merchant.
- Observe deer and rabbits, fish in the river and sell catches.
- Cook a fish meal and complete daily village requests.
- Talk to Mara the Gardener and Eren the Mountain Guide for helpful tips.

## Build with Rojo

1. Install Roblox Studio on a supported Windows or macOS computer.
2. Install Rojo.
3. Run `rojo build default.project.json --output MountainSurvival.rbxlx`.
4. Open the generated place file in Roblox Studio.
5. Publish a private test experience and enable Studio API access to test DataStoreService.

## Limitations

- Furniture uses preset placement points in the player's build area; free-form placement and persistence are not implemented.
- NPCs are static low-part-count models with rotating dialogue lines, not full animated characters or schedules.
- Garden plots are shared and crop growth resets when the server restarts.
- Crop growth currently uses a fixed 90-second timer and does not react to weather.
- GitHub Actions validates the manifest and required source files; it is not a Luau runtime test or Roblox Studio playtest.
- Mobile layout and DataStore behavior still need in-Studio testing.

## Roadmap

- 0.1–0.2: world, gathering, survival and inventory
- 0.3–0.4: construction, weather and farming
- 0.5–0.6: wildlife, fishing and village economy
- 0.7: furniture, crop variety and NPC dialogue
- Next: persistent construction, free-form placement, pet companion, NPC schedules and mobile playtesting
