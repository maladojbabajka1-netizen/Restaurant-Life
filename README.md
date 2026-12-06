# Restaurant Life 🍽️

A cozy Roblox restaurant simulator prototype built with Luau.

## Current features

### Restaurant and environment
- Expanded restaurant interior with a ceiling, warm ceiling lights, kitchen equipment, ingredient shelf, menu board, wall art, table centrepieces and indoor plants.
- Exterior facade with glass doors and windows, a cafe sign and striped awning.
- Outdoor plaza, walkway, road, parking-bay markings, street lamps, trees and benches.
- Warm lighting and atmosphere settings, with all geometry generated from Roblox parts (no external asset IDs required).

### Restaurant gameplay
- Starting cash and a Cash leaderboard stat.
- International menu with Italian, Japanese, Korean, American, Mexican, Indian and French dishes.
- Randomized customer names, age groups and categories: Local, Party, VIP, Celebrity, Superhero and K-pop Idol.
- Customers are assigned to the player who received them and walk toward available dining seats.
- Guests now have a patience timer and leave if they wait too long.
- Serving guests rewards cash; earning cash also grants XP, restaurant levels and level-up cash bonuses.
- Generated 3D food models and a short cooking animation.

### Interface and customization
- Redesigned restaurant HUD with cash, level and XP progress.
- Responsive UI scaling for narrower screens.
- Cleaner guest-order panel, serving state, toast notifications and a collapsible customization panel.
- Exterior themes and button color wardrobe.

## Install directly in Roblox Studio (no Rojo)

1. Open [StudioInstaller.lua](StudioInstaller.lua) on GitHub.
2. Open the **Raw** version and save the file to your computer.
3. Open Roblox Studio and create a Baseplate.
4. Open **View → Command Bar**.
5. Open the downloaded Lua file in a text editor, copy all of it, paste it into the Command Bar and press Enter.
6. Press **Play** to test.

Re-running the installer replaces the generated scripts. It does not intentionally delete unrelated objects in your place.

## Important prototype limitations

- This has not yet been runtime-tested in Roblox Studio, so expect possible bugs and test it before publishing.
- Cash, XP and levels are session-based; there is no DataStore saving yet.
- The restaurant is shared by all players rather than privately owned per player.
- Exterior theme changes still affect the shared planters for everyone.
- Cooking is still a simple serve action with an animation, not a full ingredient/timing minigame.
- Food and environment assets are built from Parts; they are not custom meshes.
- Customer pathfinding and seat interactions are basic and may need adjustment in a live server.
- Customer special categories are original generic NPC labels, not copies of real celebrities, superheroes or music idols.

## Next major upgrades

1. Proper cooking stations with ingredient selection and timing gameplay.
2. Private restaurant plots and per-player customization.
3. Furniture placement, restaurant expansion and unlockable equipment.
4. DataStore saving for cash, XP, levels and purchased upgrades.
5. Better NPC pathfinding, group parties, customer animations and sound effects.
