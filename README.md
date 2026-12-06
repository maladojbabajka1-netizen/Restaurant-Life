# Restaurant Life 🍽️

A cozy Roblox restaurant simulator prototype built with Luau and Rojo.

## Features in this foundation
- Generated restaurant interior, kitchen, dining tables, counter and exterior planters.
- Starting cash, Cash leaderboard stat and rewards for serving guests.
- International menu: Italian, Japanese, Korean, American, Mexican, Indian and French dishes.
- Randomized customer names, age groups and categories: Local, Party, VIP, Celebrity, Superhero and K-pop Idol.
- Customers walk toward available dining seats and sit down when a seat is free.
- Orders use unique IDs and are assigned to the player who received that guest.
- Generated 3D food models for pizza, sushi, ramen, burgers, tacos, croissants and more.
- Cooking animation: ingredients flip above a pan before the finished dish appears.
- Shirt-inspired UI buttons with collar details, soft corners and hover animations.
- Exterior themes and button color wardrobe in the settings panel.

## Setup
1. Open the repository locally with Roblox Studio and Rojo installed.
2. Run `rojo serve` in the project folder.
3. Connect the Rojo Studio plugin and sync the project.
4. Press Play to test.

You can also manually place the shared module in ReplicatedStorage/Shared, the server script in ServerScriptService, and the LocalScript in StarterPlayer/StarterPlayerScripts.

## Honest scope note
This is a playable starter foundation, not a finished published experience. It does not yet include persistent saving, a full furniture placement editor, private restaurant ownership, advanced pathfinding, or custom mesh food assets. This prototype still uses one shared restaurant world, so exterior theme changes are visible to everyone. Special guest categories use original generic characters, not copies of real celebrities, superheroes or music idols.

## Next milestones
1. Group parties, better customer pathfinding and table-service interactions.
2. Interactive ingredient selection and cooking stations.
3. Furniture placement, upgrades and full exterior editor.
4. Save data for cash, unlocks, themes and restaurant layout.
5. More detailed food models, serving trays, sounds and character outfits.