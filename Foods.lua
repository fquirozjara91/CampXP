-- Registro de comidas conocidas en WoW Forever (comprobadas en el juego).
-- Solo es un respaldo: CampXP sigue leyendo el tooltip de cada comida. Sirve para
-- reconocer una comida de XP aunque su tooltip todavía no haya cargado del todo.
--
--   xp   = % de XP que da (solo comidas de XP)
--   wf   = da Well Fed
--   keys = estadísticas que da, en orden (las abreviaturas de ns.STAT_KEYS)
local ADDON, ns = ...

ns.FOOD_DB = {
    -- (generado por tools/import_discoveries.py: no editar a mano dentro del bloque)
    -- BEGIN DISCOVERED
    [4457] = { xp = 5, wf = true, keys = { "Int" } }, -- Barbecued Buzzard Wing
    [249870] = { xp = 5, wf = true, keys = { "Heal" } }, -- Sage's Tea (Wowhead)
    [250068] = { xp = 5, wf = true, keys = { "Sta" } }, -- Savory Turtle Stew (Wowhead)
    [250069] = { xp = 5, wf = true, keys = { "Agi" } }, -- Flank au Poivre (Wowhead)
    [3726] = { xp = 5, wf = true, keys = { "Str" } }, -- Big Bear Steak
    [3729] = { xp = 5, wf = true, keys = { "Sta" } }, -- Soothing Turtle Bisque
    [12224] = { xp = 5, wf = true, keys = { "Int" } }, -- Crispy Bat Wing
    [13933] = { xp = 5, wf = true, keys = { "SP" } }, -- Lobster Stew
    [16766] = { xp = 5, wf = true, keys = { "Sta" } }, -- Undermine Clam Chowder
    [16971] = { wf = true, keys = { "Sta", "Spi" } }, -- Clamlette Surprise
    [21217] = { xp = 5, wf = true, keys = { "SP" } }, -- Sagefish Delight
    [250071] = { xp = 5, wf = true, keys = { "Str" } }, -- Steaming Stag Steak
    [263509] = { xp = 5, wf = true, keys = { "Sta" } }, -- Skywall Souffle
    [274976] = { xp = 5, wf = true, keys = { "Str" } }, -- Plain Ol' Paletusk
    [2680] = { xp = 5, wf = true, keys = { "Agi" } }, -- Spiced Wolf Meat
    [6888] = { xp = 5, wf = true, keys = { "Sta" } }, -- Herb Baked Egg
    -- END DISCOVERED
    -- comidas de raid (Classic; el tooltip del juego manda si difiere)
    [21023] = { wf = true, keys = { "Sta" } },         -- Dirge's Kickin' Chimaerok Chops
    [20452] = { xp = 5, wf = true, keys = { "Str" } }, -- Smoked Desert Dumplings (Forever: +20 Str, +5% XP; wowhead.com/forever)
    [13935] = { xp = 5, wf = true, keys = { "SP" } },  -- Baked Salmon (Forever: +28 daño de hechizos; wowhead.com/forever)
    [250075] = { xp = 5, wf = true, keys = { "Int" } }, -- Prehistoric Pulled Raptor (+20 Int; wowhead.com/forever)
    [249876] = { xp = 5, wf = true, keys = { "Spi" } }, -- Wicked Smoothie (bebida, +20 Spi; wowhead.com/forever)
    [13932] = { xp = 5, wf = true, keys = { "AP" } },  -- Poached Sunscale Salmon (Forever: +40 AP; wowhead.com/forever)
    [250072] = { xp = 5, wf = true, keys = { "Agi" } }, -- Swiftstrike Steak (Forever: +20 Agi; wowhead.com/forever)
    [250070] = { xp = 5, wf = true, keys = { "Str" } }, -- Bear Bruscitti (Forever: +20 Str 15 min, +5% XP; wowhead.com/forever)
    [250066] = { xp = 5, wf = true, keys = { "Int" } }, -- Soaring Pamplona (Forever: +20 Int; wowhead.com/forever)
    [250067] = { xp = 5, wf = true, keys = { "Int" } }, -- Bat Hachee (Forever: +20 Int; wowhead.com/forever)
    [250081] = { xp = 5, wf = true, keys = { "Sta" } }, -- Clam Linguine (Forever: +20 Sta; wowhead.com/forever)
    [13931] = { xp = 5, wf = true, keys = { "SP" } },  -- Nightfin Soup (Forever: +22 daño de hechizos, no MP5; wowhead.com/forever)
    [13928] = { xp = 5, wf = true, keys = { "Crit" } }, -- Grilled Squid (Forever: +1% crit, no Agi; wowhead.com/forever)
    [18254] = { xp = 5, wf = true, keys = { "Int" } }, -- Runn Tum Tuber Surprise (Forever: +15 Int, +5% XP; wowhead.com/forever)
    [18045] = { xp = 5, wf = true, keys = { "Agi" } }, -- Tender Wolf Steak (Forever: +15 Agi, no Sta/Spi; wowhead.com/forever)
}
