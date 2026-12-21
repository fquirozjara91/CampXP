local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
ns.db = { consLinks = {} }
ns.cdb = { endgame = { tracked = {} } }
ns.Print = function(...) end
ns.FullUpdate = function() end

-- 1) registro
check(ns.WEAPON_REG[12643].wtext == "Weighted +8" and ns.WEAPON_REG[12643].enchant == 1703, "Dense Weightstone registro")
check(ns.WEAPON_REG[20749].enchant == 2628 and ns.WEAPON_REG[20749].wtext == "Brilliant Wizard Oil", "Brilliant Wizard Oil texto + ID")
check(ns.WEAPON_REG[18262].enchant == 2506, "Elemental Sharpening Stone por ID")
check(ns:WeaponLinkState(20749) == "confirmed", "aceite confirmado desde el inicio")

-- 2) ItemLink sin texto aprendido: el registro
local l = ns:ItemLink(18262)
check(l == ns.WEAPON_REG[18262], "ItemLink devuelve registro")

-- 3) ObserveWeapon aprende el texto en silencio (vía CheckWeaponLearn)
local i = 1
local obs
while true do
  local n, v = debug.getupvalue(ns.CheckWeaponLearn, i)
  if not n then break end
  if n == "ObserveWeapon" then obs = v end
  i = i + 1
end
check(obs ~= nil, "ObserveWeapon accesible")
obs(ns, 18262, { slot = "main", text = "Sharpened (Critical)", rem = 1800, enchant = 2506 }, 1800)
check(ns.db.consLinks[18262] and ns.db.consLinks[18262].wtext == "Sharpened (Critical)", "texto aprendido")
-- ID distinto: no se aprende
ns.db.consLinks[18262] = nil
obs(ns, 18262, { slot = "main", text = "Algo raro", rem = 1800, enchant = 9999 }, 1800)
check(ns.db.consLinks[18262] == nil, "ID distinto no se aprende")
-- registro con texto (Dense Weightstone en inglés): no se toca
obs(ns, 12643, { slot = "main", text = "Weighted +8", rem = 1800, enchant = 1703 }, 1800)
check(ns.db.consLinks[12643] == nil, "registro con texto no aprende")
-- ítem fuera del registro: sigue el flujo probable
obs(ns, 999001, { slot = "main", text = "Test Oil", rem = 1800, enchant = 9026 }, 1800)
check(ns.db.consLinks[999001] and ns.db.consLinks[999001].obs and ns:WeaponLinkState(999001) == "probable", "fuera de registro: probable")

-- 4) ItemLink combinado
obs(ns, 18262, { slot = "main", text = "Sharpened (Critical)", rem = 1800, enchant = 2506 }, 1800)
local m = ns:ItemLink(18262)
check(m.wtext == "Sharpened (Critical)" and m.enchant == 2506 and m.reg and m.conf, "ItemLink combina texto + ID")
check(ns:ItemLink(18262) == m, "combinado se cachea")

-- 5) WeaponSlotRemaining: dos líneas (Windfury + aceite) en la principal, aceite por texto aprendido
ns.WeaponEnchants = function() return {
  { slot = "main", text = "Windfury 3", rem = 600 },
  { slot = "main", text = "Brilliant Wizard Oil", rem = 1500 },
  { slot = "off", rem = 900, enchant = 2506 } } end
ns.db.consLinks[18262] = nil
local r = ns:WeaponSlotRemaining(20749)
check(r.main == 1500 and r.off == 0, "aceite en la principal (texto)")
local r2 = ns:WeaponSlotRemaining(18262)
check(r2.off == 900 and r2.main == 0, "piedra elemental en la secundaria (ID)")

-- 6) Comidas
check(ns.FOOD_DB[21023].keys[1] == "Sta" and ns.FOOD_DB[18045].keys[1] == "Agi", "comidas de raid en FOOD_DB")
print(ok_all and "WEAPONS OK" or "WEAPONS FAILED")
