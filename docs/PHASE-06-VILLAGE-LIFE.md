# Phase 0.6 — Village Life

## Included
- Mountain merchant stall with server-validated fish sales and basic supply purchases.
- Fish sale values: Trout 6, Perch 10, Salmon 18 coins.
- Buy 5 berries for 5 coins or 5 wood for 8 coins.
- Cabin cooking hearth: exchange 1 Trout + 2 Berries for 1 CookedMeal.
- Eat cooked meals to restore hunger.
- Village quest board with two daily requests:
  - Deliver 5 Wood + 3 Stone for 25 coins.
  - Deliver 2 Trout for 20 coins.
- Daily claim keys use UTC date and are stored in the existing CompletedQuests profile table.

## Limitations
- Merchant and quest board use ProximityPrompt interactions rather than a full dialogue/shop GUI.
- The cooking hearth is a shared fixed world station, not a movable furniture item.
- Daily reset uses UTC date. Cross-server simultaneous claim protection and transaction locking are not implemented yet.
- DataStore and gameplay behavior still require a published Roblox experience with API access enabled and Roblox Studio playtesting.
