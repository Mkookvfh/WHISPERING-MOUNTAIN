# Phase 0.3 — Cabin Building & Crafting

## Included in this phase

- Server-authoritative construction requests.
- Per-player construction ownership attributes.
- Resource costs checked and deducted on the server.
- Proximity-to-plot validation before construction.
- Cabin floor, wall and roof extension pieces.
- Craftable campfire, workbench and wooden chair props.
- Per-player placement cap to limit instance growth.
- Mobile-friendly action buttons in the HUD.

## Controls

The HUD exposes buttons for:
- Build floor: 6 Wood
- Build wall: 8 Wood
- Build roof: 7 Wood + 2 Stone
- Craft campfire: 5 Wood + 3 Stone
- Craft workbench: 8 Wood
- Craft chair: 4 Wood

Players must stand near their assigned construction area. The server validates the request and resource balance. Clients cannot choose arbitrary world coordinates.

## Current limitations

- Construction uses predefined placement slots rather than free-form snapping.
- Construction pieces are created in Workspace and are not yet persisted.
- The construction plot layout is a prototype and should be visually checked in Roblox Studio.
- Luau runtime and multiplayer behavior still require Studio playtesting.
