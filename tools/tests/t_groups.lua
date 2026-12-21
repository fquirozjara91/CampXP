-- Grupos que no se acumulan (guía de consumibles de Icy Veins + wowhead.com/forever)
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local G = ns.CONS_BY_ITEM

-- Blasted Lands: uno a la vez
local b = G[8412]
check(b and b.key == "blasted", "Scorpok en el grupo blasted")
for _, id in ipairs({ 8410, 8423, 8424, 8411 }) do check(G[id] == b, "Blasted Lands " .. id .. " en el mismo grupo") end
-- Zanza: una a la vez, aparte de Blasted Lands
check(G[20079] and G[20079].key == "zanza" and G[20080] == G[20079] and G[20081] == G[20079], "Zanza 20079/20080/20081 juntos")
check(G[20079] ~= b, "Zanza separado de Blasted Lands")
-- Alcohol de Aguante: rangos de Rumsey + Gordok juntos; Kreeg's (Espíritu) aparte
check(G[20709] and G[20709].key == "rumsey" and G[21114] == G[20709] and G[21151] == G[20709] and G[18269] == G[20709], "Rumsey + Gordok juntos")
check(G[18284] and G[18284] ~= G[20709], "Kreeg's aparte")
-- regla de Forever: misma estadística (elixir, Juju, pergamino) no se acumula
check(G[10310] == G[9206] and G[10310] == G[12451], "Scroll of Strength IV + Greater Strength + Juju Power juntos")
check(G[10309] == G[9187], "Scroll of Agility IV + Greater Agility juntos")
check(G[10308] == G[9179] and G[9179].coverSet[10157], "Greater Intellect con pergaminos y cubierto por Arcane Intellect")
check(G[10306] == G[250347] and G[250347].coverSet[27841], "Greater Spirit con pergaminos y cubierto por Divine Spirit")
check(G[10305] == G[13445], "Scroll of Protection IV + Greater Defense juntos")
check(G[247754] == G[13454], "Minor Arcane + Greater Arcane juntos")
-- combinados aparte: su crítico sí suma
check(G[250351] ~= G[12451] and G[13452] ~= G[9187], "Grizzly y Mongoose aparte")
check(ns.FOOD_DB[13932].keys[1] == "AP" and ns.FOOD_DB[250072].keys[1] == "Agi", "Salmon (AP) y Swiftstrike (Agi)")
-- lo que la guía dice que sí se acumula: grupos distintos
check(G[13452] ~= G[12451], "Mongoose + Juju Power se acumulan")
check(G[12460] ~= G[12451], "Juju Might + Juju Power se acumulan")
check(G[9206] == G[12451], "Greater Strength y Juju Power no se acumulan")
check(G[246948] == G[12460], "Distilled Firewater y Juju Might no se acumulan")
-- Bear Bruscitti
local f = ns.FOOD_DB[250070]
check(f and f.wf and f.keys[1] == "Str" and f.xp == 5, "Bear Bruscitti en FOOD_DB")
-- ningún ítem en dos grupos, ninguna clave repetida
local seen, keys, dup = {}, {}, nil
for _, c in ipairs(ns.CONS_DB) do
    if keys[c.key] then dup = "clave " .. c.key end
    keys[c.key] = true
    for _, id in ipairs(c.items) do
        if seen[id] then dup = "ítem " .. id end
        seen[id] = true
    end
end
check(dup == nil, "sin duplicados en CONS_DB" .. (dup and (": " .. dup) or ""))
-- Dragonbreath Chili: opcional, no se vigila solo desde las bolsas
check(G[12217] and G[12217].optional, "Dragonbreath Chili opcional")
ns.cdb = { endgame = { auto = true, tracked = {} } }
ns.GetBagSnapshot = function() return { [12217] = 5, [12451] = 2 } end
ns.IsConsumableItem = function() return true end
local added = {}
ns.AddTrack = function(_, id) added[id] = true end
ns:AutoTrackBag()
check(added[12451] and not added[12217], "auto vigila Juju Power pero no el chili")
-- el chili es comida: no aparece en la grilla de consumibles
ns.ConsumableKey = function() return "k", false end
ns.IsTrackedItem = function() return false end
ns.ItemBuffReady = function() return true end
ns.PresetShown = function() return {} end
local ids = {}
for _, f in ipairs(ns:GetBagConsumables()) do ids[f.id] = true end
check(ids[12451] and not ids[12217], "grilla de consumibles sin el chili")
-- comidas de la guía de Mago (Forever)
check(ns.FOOD_DB[13928].keys[1] == "Crit" and ns.FOOD_DB[13935].keys[1] == "SP"
      and ns.FOOD_DB[250075].keys[1] == "Int" and ns.FOOD_DB[249876].keys[1] == "Spi", "Squid (Crit), Baked Salmon, Raptor, Smoothie")
-- comidas de la guía de Druida y las que Forever cambió
local FD = ns.FOOD_DB
check(FD[250081].keys[1] == "Sta" and FD[13931].keys[1] == "SP" and FD[18045].keys[1] == "Agi" and #FD[18045].keys == 1
      and FD[20452].xp == 5 and FD[18254].xp == 5, "Clam Linguine, Nightfin, Wolf Steak, Dumplings, Runn Tum")
check(FD[250066].keys[1] == "Int" and FD[250067].keys[1] == "Int", "Soaring Pamplona y Bat Hachee (Int)")
-- presets: ningún ítem queda anulado por otro de la misma lista
local COMBINED = { [13452] = 17538, [250328] = 1250918, [250337] = 1250940, [250351] = 1250986, [250329] = 1250920,
                   [250338] = 1250941, [250348] = 1250981, [13453] = 17537 }
local bad
for class, specs in pairs(ns.PRESETS) do
    for _, spec in ipairs(specs) do
        local main = {} -- los opcionales y las alternativas sí pueden repetirse
        for _, e in ipairs(spec.items) do if not e.opt then main[#main + 1] = e end end
        for _, a in ipairs(main) do
            local g = G[a.id]
            for _, b in ipairs(main) do
                local aura = COMBINED[b.id]
                if g and aura and g.coverSet[aura] and not (g.above and g.above[a.id]) then bad = class .. " " .. spec.key .. " " .. a.id end
                if g and a ~= b and G[b.id] == g then bad = class .. " " .. spec.key .. " " .. a.id .. "/" .. b.id end
            end
        end
    end
end
check(not bad, "presets sin consumibles anulados" .. (bad and (": " .. bad) or ""))
print(ok_all and "GROUPS OK" or "GROUPS FAILED")
