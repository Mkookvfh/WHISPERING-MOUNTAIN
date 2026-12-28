# Phase 0.4 — Weather & Farming Prototype

## Added
- Server-managed weather cycle: Sunny, Foggy and Rainy.
- Smooth Lighting and Atmosphere transitions.
- Four shared garden plots in a fixed garden area.
- Planting consumes 3 Berries as seeds.
- Crops mature after 90 seconds.
- Harvesting returns 6 Berries.
- Server-side distance, plot-state and inventory checks.

## Current limitations
- Weather is global to the server and is not saved.
- Rain currently changes lighting/fog only; rain particles and audio are not included.
- Garden plots are shared by players; per-player plot ownership is a follow-up.
- Crop growth is session-only and resets when the server restarts.
- Farming and weather require Roblox Studio runtime testing.
- Fishing and wildlife AI are planned for a later phase, not included in this PR.
