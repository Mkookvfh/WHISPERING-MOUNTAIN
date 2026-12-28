# Phase 0.5 — Peaceful Wildlife & Fishing

## Included
- Decorative deer and rabbit wildlife models in the mountain valley.
- Simple roaming movement around habitat anchors.
- A marked river fishing spot with a mobile-friendly ProximityPrompt.
- Fishing has a short cast delay and a five-second server cooldown.
- Fish rewards: Trout, Perch and Salmon with weighted rarity.
- Fish inventory is stored in the player's existing profile data.

## Current limitations
- Wildlife is a lightweight stylized prototype built from Parts; it has no skeletal animation, navigation mesh or advanced pathfinding.
- Wildlife movement is decorative and not yet synchronized to a dedicated animation controller.
- Fishing uses a timed server-side catch result, not a skill minigame.
- Fish persistence depends on enabling Studio API access and publishing/testing the experience.
- Studio multiplayer and mobile runtime tests are still required.
