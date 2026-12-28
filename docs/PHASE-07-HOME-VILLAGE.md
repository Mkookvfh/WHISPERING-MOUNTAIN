# Phase 0.7 — Home & Village Life

## Included
- Two craftable furniture prototypes: a small wooden table and a warm lantern.
- Three garden crop types: berries, carrots and potatoes.
- Carrot and potato seeds are purchased from the merchant using coins.
- Crops have server-side planting, growth and harvest checks.
- Two village residents provide rotating contextual dialogue through mobile-friendly ProximityPrompts.
- Inventory schema includes crop seeds and harvested produce.
- Mobile backpack and build menu display the new items and furniture recipes.

## Limitations
- Furniture is placed at preset positions in the player's build area; free-form drag placement and saving placed furniture are not included.
- NPCs are static low-part-count prototypes without pathfinding, schedules, facial animation or dialogue choice trees.
- Garden plots are shared world plots and crop growth is not persisted through server restarts.
- Crop growth is a fixed 90-second timer and does not yet react to weather or watering.
- Studio runtime, mobile layout and DataStore tests remain required.
