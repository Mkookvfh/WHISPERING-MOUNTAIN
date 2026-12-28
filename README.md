# WHISPERING MOUNTAIN

A peaceful 2.5D mountain-life game for the original PlayStation 2.

## Project direction

- **Platform:** PlayStation 2 (native ELF)
- **Language:** C
- **SDK:** PS2SDK with gsKit and libpad
- **Visual style:** hand-painted-inspired scenery built from lightweight PS2 primitives, with sprite-art planned for the next asset milestone
- **Camera:** side-view exploration with a walkable depth lane and layered parallax
- **Target:** 30 FPS at 640x448 (initial performance target, not a guarantee)
- **Development workflow:** Android + GitHub + GitHub Actions

## Current playable foundation

The Mountain Home scene now includes:

1. Sky, clouds and three mountain silhouette layers with different parallax speeds
2. Lake, shoreline highlights and a small mountain cabin
3. Two forest depth layers and a grassy foreground
4. A paper-doll character with a simple alternating walk animation
5. Horizontal world movement with a following camera
6. Up/down depth-lane movement with subtle character scaling
7. DualShock 2 D-pad and left-stick input through libpad
8. Native PS2 ELF build and verification through GitHub Actions

The current scenery and character are still procedural shapes, not final hand-painted background textures or a packed sprite atlas. This keeps the first art pass lightweight while the rendering and movement foundation is validated.

## Build

With a PS2DEV/PS2SDK environment installed:

```sh
make
```

The output is `build/WHISPERING-MOUNTAIN.elf`.

## Controls

- D-pad left/right: move across the scene
- D-pad up/down: move through the 2.5D depth lane
- Left stick: same movement as the D-pad
- START: reserved for the pause/menu flow

## Performance policy

The PS2 has 32 MB of main RAM and 4 MB of GS eDRAM. Every new feature must be measured on hardware or a compatible emulator. The 30 FPS target means a frame budget of approximately 33.3 ms. No claim of performance is considered verified until a real build and runtime test are recorded.

## Development phases

1. **2.5D Engine Foundation** — renderer, parallax, player placeholder, controller
2. **Mountain Home art pass** — hand-painted mountain, forest, cabin, lake and character sprite atlas
3. Time, lighting overlays, weather and four seasons
4. Cozy life systems — home, inventory, fishing, farming and cooking
5. Wildlife and village simulation
6. Connected exploration areas and discoveries
7. Long-term activities and seasonal events
8. Save/load, audio, optimization and hardware validation

## Repository layout

- `src/` — C implementation
- `include/` — public module interfaces
- `assets/` — sprite sheets, backgrounds, sound and music
- `data/` — scene and simulation definitions
- `.github/workflows/` — reproducible PS2 builds
