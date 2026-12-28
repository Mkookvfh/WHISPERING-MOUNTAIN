# WHISPERING MOUNTAIN

A peaceful 2.5D mountain-life game for the original PlayStation 2.

## Project direction

- **Platform:** PlayStation 2 (native ELF)
- **Language:** C
- **SDK:** PS2SDK with gsKit and libpad
- **Visual style:** hand-painted 2D sprites and layered parallax backgrounds
- **Camera:** side-view exploration with a small walkable depth lane
- **Target:** 30 FPS at 640x448 (initial performance target, not a guarantee)
- **Development workflow:** Android + GitHub + GitHub Actions

## Phase 1 scope

The first milestone establishes the native PS2 build pipeline and a playable 2.5D scene foundation:

1. PS2SDK Makefile and CI build
2. GS screen initialization and frame synchronization
3. Five parallax scenery bands
4. A temporary paper-style player placeholder
5. DualShock 2 input through libpad
6. A stable 30 FPS frame pacing target

The first scene uses procedural flat-color shapes as placeholders. Hand-painted texture atlases and final character animation sheets will be added after the renderer and asset pipeline are validated.

## Build

With a PS2DEV/PS2SDK environment installed:

```sh
make
```

The output is `build/WHISPERING-MOUNTAIN.elf`.

## Controls (Phase 1)

- D-pad: move the placeholder character
- START: reserved for the in-game pause/menu flow

## Performance policy

The PS2 has 32 MB of main RAM and 4 MB of GS eDRAM. Every new feature must be measured on hardware or a compatible emulator. The 30 FPS target means a frame budget of approximately 33.3 ms. No claim of performance is considered verified until a real build and runtime test are recorded.

## Development phases

1. **2.5D Engine Foundation** — renderer, parallax, player placeholder, controller
2. Environment art — mountain, forest, cabin, lake and scene transitions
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
