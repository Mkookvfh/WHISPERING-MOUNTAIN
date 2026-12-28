# Weather, fog and rain

The outdoor scene has a lightweight daily weather cycle.

## Weather calendar

Weather changes once per in-game day and follows a repeatable eight-day pattern:
- Days 0, 4 and 7: clear
- Days 1 and 5: cloudy
- Days 2 and 6: mist
- Day 3: rain

The cycle repeats after day 7.

## Rendering

- Cloudy: muted sky palette and slowly drifting cloud shapes.
- Mist: a few broad, slowly drifting low-contrast bands across the landscape.
- Rain: a limited set of short line primitives, animated using the frame counter.
- Effects are drawn only in the outdoor scene; cabin interior remains sheltered.

## PS2 performance

- No new textures, models, audio streams, or dynamic allocations.
- Rain is capped at 34 line primitives per frame.
- Fog uses three broad rectangles; cloud weather uses two cloud shapes.
- Effects reuse the existing scene palette and gsKit primitive renderer.

This is a first-pass visual weather system. It should be checked in an emulator or on hardware for appearance and frame pacing before adding weather audio or more particle effects.
