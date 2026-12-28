# Scene mood and color grading

The outdoor scene now applies a lightweight time-driven mood tint. It reuses the existing day/night clock and does not load extra textures or allocate additional GS VRAM.

## Mood schedule

- Dawn (0.18-0.27): Hope — warm golden tint.
- Morning/day (0.27-0.55): Cheerful — soft green tint.
- Afternoon (0.55-0.72): Tranquility — warm, muted tint.
- Sunset (0.72-0.86): Hope — warm tint.
- Evening (0.86-0.96): Solitude — cool blue-gray tint.
- Night (0.96-0.18): Mysterious — deeper blue tint.

## Technical notes

- Mood selection is a small CPU-side enum update once per frame.
- Color grading is applied while calculating existing scene primitive colors.
- No additional textures, particles, or VRAM allocations are introduced.
- Cabin interior colors remain intentionally warm and readable.
- This is a first-pass palette system; weather, seasonal palettes, and smooth interpolation can be added later after visual validation on emulator/hardware.
