-- Presets con alternativas: todas a la vista en la grilla, pero basta con una
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local G = ns.CONS_BY_ITEM
ITEM_SPELLS[250351], ITEM_SPELLS[13452], ITEM_SPELLS[250328] = 1250986, 17538, 1250918
local CLASS, BAG, FAV = "SHAMAN", {}, nil
UnitClass = function() return CLASS, CLASS end
UnitLevel = function() return 60 end
ns.IsEndgame = function() return true end
ns.GetItemCount = function(id) return BAG[id] or 0 end
ns.GetBagSnapshot = function() return BAG end
ns.GetItemName = function(id) return "item" .. id end
ns.ItemStatSig = function() return nil end
ns.IsPermanentEnhancement = function() return false end
ns.IsFavorite = function(_, id) return FAV == id end
ns.LinkedBuffName = function() return nil end
ns.ItemUseText = function() return "use" end
ns.IsWeaponItem = function(id) return ns.WEAPON_DB[id] ~= nil end
ns.IsConsumableItem = function(id) return G[id] ~= nil or ns.WEAPON_DB[id] ~= nil end
ns.HasOffhandWeapon = function() return false end
local ENCH = {}
ns.WeaponEnchants = function() return ENCH end
ns.db = { consLinks = {} }

local function start(class, spec, tier, bag, auras, auto)
    CLASS, BAG, ENCH, FAV = class, bag, {}, nil
    ns.cdb = { endgame = { auto = auto ~= false, warnMin = 10, tracked = {}, ignored = {}, preset = { spec = spec, tier = tier } } }
    ns.auras = auras or {}
end
local function compute()
    local s = {}
    ns:ComputeConsumables(s, NOW)
    ns.state = ns.state or {}
    ns.state.consumables = s
    local by = {}
    for _, r in ipairs(s.list) do by[r.key] = r end
    return s, by
end
local function buff(name, rem) return { name = name, own = true, expirationTime = NOW + (rem or 3000), duration = 3600 } end

-- datos: toda la lista está en el registro, sin repetidos y con nombre definido
local bad
for class, specs in pairs(ns.PRESETS) do
    for _, spec in ipairs(specs) do
        local seen = {}
        local function one(id, kind)
            local where = class .. " " .. spec.key .. " " .. tostring(id)
            if not id then bad = where .. " nil" return end
            if seen[id] then bad = where .. " repetido" end
            seen[id] = true
            if kind == "food" then
                if not ns.FOOD_DB[id] and not (G[id] and G[id].food) then bad = where .. " no está en FOOD_DB" end
            elseif not G[id] and not ns.WEAPON_DB[id] then bad = where .. " no está en el registro" end
        end
        for _, e in ipairs(spec.items) do
            one(e.id, e.kind)
            for _, a in ipairs(e.alts or {}) do one(a, e.kind) end
        end
    end
end
check(not bad, "presets: IDs en el registro y sin repetir" .. (bad and (": " .. bad) or ""))

-- grilla: recomendados + alternativas a la vista, aunque lleves otro del mismo grupo
start("SHAMAN", "enh", 3, { [13512] = 1, [250351] = 2 })
local s, by = compute()
local ids = {}
for _, f in ipairs(ns:GetBagConsumables()) do ids[f.id] = (ids[f.id] or 0) + 1 end
for _, id in ipairs({ 13452, 250351, 9206, 12451, 12820, 246948, 12460, 3824, 20750, 20747, 13512, 274275, 274273, 274274, 13510, 8410 }) do
    check(ids[id] == 1, "grilla de Mejora muestra " .. id .. " una vez")
end
check(#ns:PresetShown("food") == 8, "comidas de Mejora: 7 + chili")
-- contador: solo los recomendados (Mongoose, Fuerza, AP, aceite, R.O.I.D.S., frasco)
check(s.trackedCount == 6, "cuenta 6 recomendados, no las alternativas (" .. s.trackedCount .. ")")

-- Grizzly (alternativa, otro grupo) en las bolsas: no pide comprar Mongoose
local mon = by["db:" .. G[13452].key]
check(mon and not mon.buy and mon.count == 2 and mon.itemId == 250351, "Grizzly en bolsas vale por Mongoose")
check(not by["db:grizzly"], "Grizzly no sale como fila aparte")
-- Grizzly activo: cumple, con su tiempo y su aviso de expiración
start("SHAMAN", "enh", 2, { [250351] = 2 }, { [1250986] = buff("Elixir of the Grizzly", 300) })
s, by = compute()
mon = by["db:" .. G[13452].key]
check(mon.active and mon.remaining == 300 and mon.expiring and mon.label == "Elixir of the Grizzly", "Grizzly activo cumple y avisa al expirar")
check(ns:ItemBuffReady(250351), "check verde en Grizzly aunque no tenga fila")
check(by["db:str"].coveredBy == "Elixir of the Grizzly", "y cubre la Fuerza")
-- mismo grupo: Juju Power vale por Greater Strength, también sin vigilancia automática
start("SHAMAN", "enh", 2, { [12451] = 1 }, {}, false)
s, by = compute()
check(by["db:str"].count == 1 and not by["db:str"].buy and by["db:str"].itemId == 12451, "Juju Power vale por Greater Strength")
-- aceite alternativo puesto, sin vigilancia automática
start("SHAMAN", "enh", 2, { [20750] = 1 }, {}, false)
ENCH = { { slot = "main", text = "Wizard Oil", rem = 1500, enchant = 2627, key = "main:Wizard Oil" } }
s, by = compute()
check(by.weapon and by.weapon.active and by.weapon.remaining == 1500, "Wizard Oil vale por Shadow Oil")
-- sin nada: se pide comprar el recomendado, no la alternativa
start("SHAMAN", "enh", 3, {})
s, by = compute()
local names = {}
for _, r in ipairs(s.list) do if r.buy then names[r.itemId] = true end end
check(names[13452] and names[9206] and names[13512] and names[3824] and not names[250351] and not names[12451], "comprar: solo recomendados")
-- opcional en las bolsas: se ve, no cuenta
start("WARRIOR", "dps", 3, { [21151] = 1 })
s, by = compute()
check(by["db:rumsey"] and by["db:rumsey"].offList, "el ron es opcional: no cuenta")
-- nivel Casual: sin elixires ni sus alternativas
start("PALADIN", "ret", 1, {})
check(#ns:PresetShown("cons") == 0 and #ns:PresetShown("food") == 4, "Casual: solo comidas")
-- cazador: Ferocity da la Fuerza que falta junto a Mongoose; Greater Agility vale por Mongoose
ITEM_SPELLS[250350], ITEM_SPELLS[9187] = 1250985, 11334
start("HUNTER", "all", 3, { [250350] = 1, [9187] = 1 }, { [1250985] = buff("Elixir of Ferocity") })
s, by = compute()
check(by["db:str"].active and by["db:" .. G[13452].key].itemId == 9187 and s.trackedCount == 7, "Cazador: alternativas y 7 recomendados (" .. s.trackedCount .. ")")
start("WARLOCK", "all", 3, {})
s = compute()
check(s.trackedCount == 6 and #ns:PresetShown("cons") == 11, "Brujo: 6 recomendados, 11 a la vista")
start("WARLOCK", "destro", 3, {})
s, by = compute()
check(s.trackedCount == 7 and by["db:fire"], "Destrucción: suma Elixir of Fire Power")
-- captura de Felipe: Lesser Wizard Oil (el último, ya sin stock) junto a Windfury 4
local LWO = { slot = "main", text = "Lesser Wizard Oil", rem = 1800, key = "main:Lesser Wizard Oil" }
local WF = { slot = "main", text = "Windfury 4", rem = 3540, enchant = 1669, key = "main:Windfury 4" }
start("SHAMAN", "enh", 3, { [20750] = 2, [12643] = 10 })
ENCH = { LWO, WF }
s, by = compute()
check(by.weapon.active and by.weapon.remaining == 1800, "aceite puesto que ya no está en las bolsas: cumple con su tiempo")
ENCH = { WF }
s, by = compute()
check(not by.weapon.active, "solo la imbuición: falta el aceite")
start("SHAMAN", nil, 3, { [20750] = 2 }, {}, false)
ns.cdb.endgame.tracked.weapon = { items = { [20750] = true }, weapon = true, label = "Weapon" }
ENCH = { LWO, WF }
s, by = compute()
check(not by.weapon.active, "vigilando a mano solo Wizard Oil: otro aceite no vale")
-- casos de la revisión de la 1.5.0
ITEM_SPELLS[10309] = 12174
start("HUNTER", "all", 2, { [13452] = 1 }, { [12174] = buff("Agility") })
ns.CONS_BY_KEY.agi.useDone = nil
s, by = compute()
check(not by["db:" .. G[13452].key].active, "un pergamino de Agilidad no vale por Mongoose")
start("WARRIOR", "dps", 3, { [9206] = 1 }, { [1250986] = buff("Elixir of the Grizzly") })
s, by = compute()
check(by["db:str"].coveredBy == "Elixir of the Grizzly", "Grizzly puesto y solo Greater Strength en bolsas: no lo pide")
start("WARRIOR", "dps", 3, { [12451] = 1 }, { [1250986] = buff("Elixir of the Grizzly") })
s, by = compute()
check(not by["db:str"].active, "con Juju Power en bolsas sí lo pide")
start("WARRIOR", "dps", 3, {}, { [1250986] = buff("Elixir of the Grizzly") })
s, by = compute()
check(by["db:str"].buy and by["db:str"].itemId == 12451, "sin nada de Fuerza: comprar Juju Power")
start("PALADIN", "ret", 2, { [9187] = 1 }, { [17538] = buff("Elixir of the Mongoose") })
s, by = compute()
check(by["db:str"].buy and by["db:str"].itemId == 9206, "Greater Agility anulado por Mongoose no reemplaza a la Fuerza")
start("WARRIOR", "dps", 2, { [12217] = 2 })
ns.cdb.endgame.tracked["db:chili"] = { items = { [12217] = true }, cat = "chili", label = "chili" }
s, by = compute()
check(by["db:chili"] and not by["db:chili"].offList, "chili marcado a mano: cuenta y avisa")
-- stock bajo: no avisa de lo que ya está cubierto
local msg
ns.Notify = function(_, m) msg = m end
ns.SoundFor = function() end
ns.ScanAuras = function() end
ns.AurasLocked = function() return false end
ns.CAT = { consumables = {} }
start("PALADIN", "ret", 2, {}, { [1250986] = buff("Elixir of the Grizzly") })
ns.cdb.endgame.lowStock, ns.cdb.endgame.presetBuy, ns.cdb.enabled = 2, false, { consumables = true }
ns.ComputeState = function() compute() end
ns:CheckConsumables("instance", true)
check(not (msg and msg:find("item9206", 1, true)), "cubierto por Grizzly: sin aviso de stock bajo")
start("PALADIN", "ret", 2, { [9206] = 1 }, {})
ns.cdb.endgame.lowStock, ns.cdb.endgame.presetBuy, ns.cdb.enabled = 2, false, { consumables = true }
ns:CheckConsumables("instance", true)
check(msg and msg:find("item9206", 1, true), "sin cubrir: sí avisa del stock bajo")
-- comida del preset: se pide comprar solo sin Well Fed puesto
start("SHAMAN", "enh", 1, {})
ns.cdb.endgame.lowStock, ns.cdb.enabled = 0, { consumables = true }
msg, ns.state.food = nil, { active = false }
ns:CheckConsumables("instance", true)
check(msg and msg:find("item13928", 1, true), "sin Well Fed ni comida: pide Grilled Squid")
msg, ns.state.food = nil, { active = true }
ns:CheckConsumables("instance", true)
check(msg == nil, "con Well Fed puesto: no pide comida")
msg, ns.state.food = nil, { active = true, remaining = 60 }
ns:CheckConsumables("instance", true)
check(msg and msg:find("item13928", 1, true), "Well Fed por vencer: pide comida")
print(ok_all and "PRESETS OK" or "PRESETS FAILED")
