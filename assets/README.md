# Art assets

This directory stores source art for WHISPERING MOUNTAIN.

## Player sprite sheet contract

- File: `characters/player_walk_4dir.png`
- Layout: 4 columns (walk frames) x 4 rows (front, back, left, right)
- Frame size: 48x64 pixels (sheet: 192x256)
- Frame 0 is also the idle pose
- RGBA PNG with transparent background; upload as a binary file

## PS2 runtime import

The PlayStation 2 GS does not sample PNG files directly. Source PNGs must be converted during the build into a GS-compatible texture payload (CT32 or a tested indexed format), with dimensions padded to power-of-two where required by the GS texture path. The runtime then uploads the generated pixel data with gsKit and draws the selected UV frame.

Do not load a PNG from a host filesystem at runtime: the ELF build and OPL launch do not guarantee a mounted asset path. Keep the generated texture data linked into the ELF until a deliberate CDVD/mass-storage asset loader exists.

## Asset quality checks

- Preserve alpha transparency; do not bake checkerboard backgrounds.
- Inspect keyed edges for JPG halos.
- Keep sprite frame bounds consistent and feet aligned.
- Prefer 32-bit or indexed color only after visual validation.
- Track texture memory usage against the 4 MB GS eDRAM budget.
