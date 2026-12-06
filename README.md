# Restaurant Life 🍽️

A Roblox restaurant simulator prototype set on a Paris boulevard.

## Latest update

- Paris street map with a boulevard leading from the restaurant towards a large Eiffel Tower landmark.
- French-Italian cafe facade, stone walls, window openings, double glass entrance doors and a redesigned kitchen.
- Restaurant owner can open or close the restaurant; new guests only arrive while it is open.
- Players manually cook each guest's order at the kitchen before they can serve it.
- Cooking uses a short animated stove/pan sequence and creates a prepared dish.
- Guests have a live 120-second patience countdown and leave when it expires.
- NPCs receive basic shirt/pants clothing and stylized body colours.
- K-pop idol guests use real member names from groups including BTS, BLACKPINK, TWICE, Stray Kids, aespa and NewJeans. They are rare special visitors (0.8% roll); their Roblox characters are generic stylized avatars, not exact real-person face replicas.
- Celebrity and VIP categories are also rare, with VIPs and celebrities appearing less often than ordinary locals.
- Responsive HUD shows the current order, wait time, cook action, serve action and open/close control.

## Install or update directly in Roblox Studio (no Rojo)

For a new place, use [StudioInstaller.lua](StudioInstaller.lua).

For an existing place that already has the earlier Restaurant Life installer, use [StudioFeaturePatch.lua](StudioFeaturePatch.lua):

1. Open the file on GitHub and select **Raw**.
2. Save it as a Lua file on your PC.
3. Open Roblox Studio and your Restaurant Life place in **Edit** mode.
4. Open **View → Command Bar**.
5. Open the downloaded Lua file in a text editor, copy all of it, paste it into the Command Bar and press Enter.
6. Press **Play** to test the update.

The patch replaces only the Restaurant Life scripts and shared game config. It does not require Rojo.

## Prototype limitations

- The updated scripts have not been runtime-tested in Roblox Studio. Test in Play mode and inspect the Output window before publishing.
- K-pop guests have real member names, but their Roblox faces/avatars are generic stylized NPCs; exact real-person likenesses are not included.
- Cash, XP and levels are session-based; DataStore saving is not implemented yet.
- The restaurant is shared by all players rather than privately owned per player.
- The cooking process is a timed animation, not a detailed ingredient-selection minigame.
- The Paris map and Eiffel Tower are generated from Roblox Parts rather than custom meshes.
- Customer pathfinding and table seating are basic and may need adjustment in a live server.
