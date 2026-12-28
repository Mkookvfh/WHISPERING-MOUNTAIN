# WHISPERING MOUNTAIN

A peaceful 2.5D mountain-life game for the original PlayStation 2.

## Project direction

- **Platform:** PlayStation 2 (native ELF)
- **Language:** C
- **SDK:** PS2SDK with gsKit and libpad
- **Visual style:** peaceful mountain scenery, layered parallax and a cozy wooden cabin
- **Camera:** side-view exploration with a walkable depth lane and layered parallax
- **Target:** 30 FPS at 640x448 (initial performance target, not a guarantee)
- **Development workflow:** Android + GitHub + GitHub Actions

## Current foundation

1. Mountain Home scene with sky, clouds, three mountain layers, lake and forest depth layers
2. Horizontal movement, camera follow and up/down depth-lane movement
3. Direction-aware player renderer: uses an embedded four-direction, four-frame RGBA sprite sheet when `assets/characters/player_walk_4dir.png` is present, with the original paper-doll renderer retained as a safe fallback
4. DualShock 2 D-pad and left-stick controls through libpad
5. Cabin interaction: approach the cabin and press **CROSS** to enter
6. Cozy cabin interior with a bed, table, fireplace, window and exit door
7. Press **CIRCLE** inside the cabin to return outdoors
8. A simple repeating day/night lighting cycle, including a warmer cabin window at night
9. Native PS2 ELF build and verification through GitHub Actions

The environment is still rendered from lightweight PS2 primitives. The sprite import pipeline is implemented, but the actual player PNG has not yet been added to this repository. Until `assets/characters/player_walk.png` is supplied in the exact 240x64 RGBA format, the game deliberately keeps the original paper-doll character.

## Controls

- D-pad left/right: walk
- D-pad up/down: move through the 2.5D depth lane
- Left stick: same movement as the D-pad
- CROSS near the cabin: enter
- CIRCLE inside the cabin: exit
- START: reserved for the pause/menu flow

## Build

With a PS2DEV/PS2SDK environment installed:

```sh
make
```

The output is `build/WHISPERING-MOUNTAIN.elf`.

## Performance policy

The PS2 has 32 MB of main RAM and 4 MB of GS eDRAM. Every new feature must be measured on hardware or a compatible emulator. The 30 FPS target means a frame budget of approximately 33.3 ms. No claim of performance is considered verified until a real build and runtime test are recorded.

## Development phases

1. **2.5D Engine Foundation** — renderer, parallax, player movement, camera and controller
2. **Mountain Home interaction** — cabin entry/exit and day/night lighting (implemented prototype)
3. **Art asset pass** — hand-painted mountain, forest, cabin, lake and character sprite atlas
4. Time, weather, lighting overlays and four seasons
5. Cozy life systems — home, inventory, fishing, gardening and cooking
6. Wildlife and gentle world events
7. Save/load, audio, optimization and hardware validation

## Repository layout

- `src/` — C implementation
- `include/` — public module interfaces
- `assets/` — source sprite sheets, backgrounds, sound and music
- `tools/convert_player_sprite.py` — validates and converts the player sheet into an embedded GS CT32 texture
- `data/` — scene and simulation definitions
- `.github/workflows/` — reproducible PS2 builds
