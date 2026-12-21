-- Piedra + Windfury en la misma arma: la API informa un solo encantamiento; el ID va a la línea
-- cuyo tiempo coincide, y la piedra elemental (registro solo con ID) no aprende el texto de Windfury.
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
ns.db = { consLinks = {} }
ns.cdb = { endgame = { tracked = {} } }
ns.Print = function(...) end
ns.FullUpdate = function() end

local LINES, API = {}, {}
C_TooltipInfo = { GetInventoryItem = function(_, slot)
    local out = {}
    for _, t in ipairs(LINES[slot] or {}) do out[#out + 1] = { leftText = t } end
    return { lines = out }
end }
GetWeaponEnchantInfo = function()
    local m, o = API[16] or {}, API[17] or {}
    return m.has, m.ms, 0, m.id, o.has, o.ms, 0, o.id, nil, nil, nil, nil
end

local function find(list, slot, text)
    for _, e in ipairs(list) do if e.slot == slot and e.text == text then return e end end
end

-- 1) piedra (29 min) + Windfury (5 min): la API ve la piedra
LINES[16] = { "Sharpened (Critical) (29 min)", "Windfury 3 (5 min)" }
API[16] = { has = true, ms = 1750 * 1000, id = 2506 }
local l = ns.WeaponEnchants()
local stone, wf = find(l, "main", "Sharpened"), find(l, "main", "Windfury 3")
check(stone and stone.enchant == 2506 and stone.rem == 1750, "ID y tiempo exacto a la piedra")
check(wf and wf.enchant == nil and wf.rem == 300, "Windfury sin ID")

-- 2) la API ve Windfury: el ID va a esa línea, no a la piedra
API[16] = { has = true, ms = 290 * 1000, id = 563 }
l = ns.WeaponEnchants()
check(find(l, "main", "Windfury 3").enchant == 563 and find(l, "main", "Sharpened").enchant == nil, "ID a Windfury")

-- 3) tiempos parecidos: ambiguo, nadie recibe el ID
LINES[16] = { "Sharpened (Critical) (29 min)", "Windfury 3 (29 min)" }
API[16] = { has = true, ms = 1750 * 1000, id = 2506 }
l = ns.WeaponEnchants()
check(find(l, "main", "Sharpened").enchant == nil and find(l, "main", "Windfury 3").enchant == nil, "ambiguo: sin ID")

-- 4) una sola línea: como antes
LINES[16] = { "Weighted +8 (30 min)" }
API[16] = { has = true, ms = 1795 * 1000, id = 1703 }
l = ns.WeaponEnchants()
check(find(l, "main", "Weighted +8").enchant == 1703, "una línea: ID de la API")

-- 5) aprendizaje: sin ID en la línea no se aprende el texto (podría ser Windfury)
local obs, i = nil, 1
while true do
    local n, v = debug.getupvalue(ns.CheckWeaponLearn, i)
    if not n then break end
    if n == "ObserveWeapon" then obs = v end
    i = i + 1
end
obs(ns, 18262, { slot = "main", text = "Windfury 3", rem = 300 }, 1800)
check(ns.db.consLinks[18262] == nil, "sin ID no aprende Windfury como texto de la piedra")
obs(ns, 18262, { slot = "main", text = "Sharpened", rem = 1750, enchant = 2506 }, 1800)
check(ns.db.consLinks[18262] and ns.db.consLinks[18262].wtext == "Sharpened", "con ID coincidente aprende")

-- 6) seguimiento con Windfury presente: la piedra se encuentra por ID
LINES[16] = { "Sharpened (Critical) (29 min)", "Windfury 3 (5 min)" }
API[16] = { has = true, ms = 1750 * 1000, id = 2506 }
ns.db.consLinks[18262] = nil
local r = ns:WeaponSlotRemaining(18262)
check(r.main == 1750, "WeaponSlotRemaining encuentra la piedra por ID")

-- chamán: imbuición propia + aceite en la misma arma (guía de Mejora)
ns.db.consLinks = {}
LINES[16] = { "Frostbrand 4 (29 min)", "Shadow Oil (12 min)" }
API[16] = { has = true, ms = 1750 * 1000, id = 2 }
check(ns:WeaponSlotRemaining(3824).main == 720, "Shadow Oil junto a la imbuición")
check(ns:WeaponSlotRemaining(3829).main == 0, "Frostbrand no cuenta como Frost Oil")
LINES[16] = { "Windfury 4 (29 min)", "Lesser Mana Oil (12 min)" }
check(ns:WeaponSlotRemaining(20747).main == 720 and ns:WeaponSlotRemaining(3824).main == 0, "Lesser Mana Oil junto a Windfury")
print(ok_all and "WINDFURY OK" or "WINDFURY FAILED")
