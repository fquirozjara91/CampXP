-- Generado desde CHANGELOG.md por tools/gen_changelog.py (no editar a mano)
local ADDON, ns = ...
ns.CHANGELOG = [[
## Unreleased
- New (Leveling): in dungeons, CampXP reminds your party about XP food in party chat, when you enter and when your own XP food is about to end. Only out of combat and at most once every 10 minutes, even if several players use CampXP. On by default: turn it off or change the message in Settings > Notifications.
- The party reminder can also work outside dungeons (off by default). Choose when it is sent (buff about to end, no buff, or both) and set the time for each.

## 1.5.2
- New option: show or hide regular food and water (no stats or XP) in the food grid. Right-click the food icon or use the settings window.
- New option: hide the CampXP icons in combat. They come back when the fight ends. Right-click any icon or use the settings window.
- Design settings: the grid preview now shows the number of columns you choose (it shrinks to fit when the grid is wide).
- Food list: added Spiced Wolf Meat and Herb Baked Egg.

## 1.5.1
- Fixed: a weapon stone, oil or poison already on your weapon showed as missing when you had none left in your bags.
- Fixed: the food icon in End Game now shows the stat of your Well Fed (e.g. "+28 SP") for foods that also give XP.
- Consumables tooltip: optional items and items outside your preset now show as "not active" in grey instead of "missing" in red.
- The dungeon/raid reminder no longer asks you to buy food while you are Well Fed (unless it is about to run out).

## 1.5.0
- **Presets rebuilt from the WoW Forever class guides**: updated lists for Warrior, Rogue, Mage, Druid, Hunter, Warlock, Enhancement Shaman and Retribution Paladin. Warlock now has a separate Destruction preset.
- **Every option in sight**: the Food and Consumables grids now also show the alternatives for each slot (another food, another flask, Elixir of the Grizzly instead of Mongoose...) and optional extras. Any one of the alternatives fulfills the slot; optional extras never count as missing.
- **WoW Forever stacking rules**: elixirs, Jujus and scrolls that give the same stat now count as one buff, and so do the Blasted Lands buffs, the Zanza potions and Stamina drinks.
- **Combined elixirs cover the simple ones they replace**: with Elixir of the Phalanx up, CampXP no longer asks for health or armor elixirs. The same goes for Mongoose, Cunning, Owl, Whale, Sages, Grizzly and Brute Force and their stats.
- Elixir of the Sages is only considered covered when you have both Arcane Intellect and Divine Spirit.
- Dragonbreath Chili appears in the Food grid; right-click it to track its buff (it stacks with Well Fed).
- New weapon consumables recognized right away: Shadow Oil, Frost Oil, Rough and Coarse Sharpening Stones.
- More foods recognized (Clam Linguine, Bear Bruscitti, Baked Salmon, Swiftstrike Steak and others), and foods whose stats changed in Forever are now correct (Grilled Squid, Nightfin Soup, Tender Wolf Steak).
- Fixed: with a sharpening stone or oil and Windfury (or another imbue) on the same weapon, CampXP could mix them up.

## 1.4.9
- Camp grid: professions are detected more reliably, and the grid updates by itself when you learn or unlearn a profession.
- Weapon consumables: Dense Weightstone, Elemental Sharpening Stone and all wizard and mana oils are now recognized right away.
- Improved consumable and food detection: raid buff foods and more foods (Big Bear Steak, Lobster Stew, Sagefish Delight, Steaming Stag Steak and others), Warmed Rumsey Rum with Cream, and more consumables verified in-game (flasks, Elixir of the Grizzly, max health and spell power elixirs).
- Troll's Blood potions of every rank, and the Rat, Frog and Cat familiar scrolls, now count as the same buff (only the best one is needed).
- Fixed: CampXP no longer tries to read buffs while the game hides them (combat or restricted content); it keeps the last known state and checks again when they are available.

## 1.4.8
- Sleeping Bag: the "missing" alert now only fires when you don't have Well-Rested and the bag is off cooldown, with a clearer message ("Sleeping Bag ready: you don't have Well-Rested"). If the bag is on cooldown, it waits and alerts when it's ready.
- Fixed: Leatherworking armor kits (permanent enhancements) were listed as weapon consumables (like stones, oils or poisons).

## 1.4.7
- End Game: **presets by spec**. Right-click the Consumables icon, pick your spec (all classes) and a level: Casual (food), Gamer (+ main elixirs) or Hardcore (+ scroll and flask). Based on a WoW Forever consumables guide.
  - The Consumables and Food grids show your spec's items first, then the ones you're missing in grey, then everything else.
  - The counter counts the whole list, and entering a dungeon/raid (or a ready check) tells you what you still need to buy.
  - Click a grey item with the Auction House open to search for it (uses Auctionator if installed).
- Right-click menus on the Food, Camp and Sleeping Bag icons: alerts for that icon, preferred food, ask before eating food without XP, hide the icon and open settings.
- Camp grid option: show only (and all) camp items of your professions; the ones you don't have appear in grey with Auction House search. `/cxp prof` shows the professions detected.
- Sleeping Bag: optional reminder when you start resting without 3 stacks of Well-Rested.
- Distilled Firewater and Winterfall Firewater now count as the same buff.
- Fixed: a buff from another player with the same stat (e.g. Blessing of Might) marked a consumable as already applied.
- Consumable data updated: Elixir of Holy Power, Elixir of Cunning, Instant Poison VI and the new Hyjal foods.

## 1.4.6
- Fixed: Lua error "attempt to perform boolean test on a secret boolean value" in SuppressReason (the game now hides some player states, such as AFK, from addons in certain situations).

## 1.4.5
- End Game: when dual wielding, clicking a weapon stone, oil or poison in the Consumables grid now shows your two weapons (main hand left, off-hand right, same look as the grid) so you choose where to apply it. With one weapon it is applied directly, as before.
- Weapon stones, oils and poisons are linked to their enchant more carefully: a new one starts as "probable" and becomes "confirmed" after 3 matching applications (shown in its tooltip). Applying two things at once no longer links the wrong enchant.
- Known sharpening stones, weightstones and rogue poisons are recognized right away.
- Fixed: poisons were not read correctly from the weapon tooltip.
- Improved consumable detection data.

## 1.4.2
- End Game: foods that give movement speed (e.g. Sweetpaw Jam) now show "Mov" instead of "WF", with its own color in Design.
- Improved consumable and food detection: CampXP now ships with a registry of known foods and verified data for consumables (new Forever elixirs, Mageblood and Fortitude ranks), so they are recognized right away.
- Fixed: eating and then drinking credited the Well Fed to the drink.
- Fixed: weapon stones and oils are now linked to their enchant reliably the first time you apply them.
- Flask of Petrification is no longer listed as a consumable (it only lasts 1 minute).

## 1.4.1
- New CampXP logo on the minimap button and in the AddOns list.
- Favorites: right-click a food or consumable in the grid to mark it; favorites show a star, come first and are the item the icon uses.
- Food grid: right-click opens a menu (favorite, what CampXP detected, report a problem) instead of eating.
- End Game: foods with several stats show one badge line per stat in its own color (e.g. Sta / Spi).

## 1.4.0
- New Leveling / End Game mode (`/cxp mode`), offered when you reach level 60. End Game is in beta.
- End Game: Sleeping Bag and XP tracking hidden; food shows its Well Fed stat (e.g. "+6 Sta/Spi").
- New Consumables icon: tracks the elixirs, flasks, scrolls and weapon stones/oils in your bags, with reminders on dungeon/raid entry and ready check.
- Consumables registry: buffs that don't stack count as one, and class buffs (e.g. Arcane Intellect) cover their scroll.
- New settings window with tabs: General, Tooltip, Design, Notifications and Changelog.
- Tooltip: choose per icon which lines show always, only with Shift, or never, with a live preview.
- Design: icon size, spacing, orientation, text sizes, grid columns/size, and stat colors in the grid (End Game), with a live preview.
- Notifications: big text position/size, chat and flash toggles, sounds per alert, more "don't alert when" options and test buttons.

## 1.3.1
- Fixed: XP food eaten for the first time (e.g. Seasoned Wolf Kabob) was sometimes not recognized until eaten again.
- Thanks to the Sioul clan for the feedback!

## 1.3.0
- Pouch of Violet Dust (toy) now shows in the camp grid when you own it.

## 1.2.3
- XP lost is now always counted when a buff is missing, even if you don't carry the item.

## 1.2.2
- The Sleeping Bag icon stays hidden until you complete "This Must Be the Place" (level 14).

## 1.2.1
- Fixed: XP food losses were also counted on quest XP (food only boosts kills).

## 1.2.0
- New icon styles: Round (default), Minimal and Classic (`/cxp style`).
- Grids follow the icon style; in Round they slide in and out from the icons.
- Tooltips now use your default tooltip position (Edit Mode).

## 1.1.1
- Food and camp items are used from your smallest stack first.

## 1.1.0
- New camp picker: Campfire Kits and camp features in a grid.
- One-click Sleeping Bag.
- Configurable grid position.
- Removed the "use next consumable" key binding.
- Fixed unrelated items showing on the Campfire / Sleeping Bag icons.

## 1.0.0
- Initial release: Camp Benefits, Well-Rested and XP food tracking, food picker, XP lost tracking, alerts and minimap button. English and Spanish.
]]
