-- Opción "mostrar comida y agua normales" de la grilla (textos de wowhead.com/forever)
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local TIP = {
    [8079] = "Use: Restores 5048 mana over 30 sec.  Must remain seated while drinking.",
    [8952] = "Use: Restores 2585 health over 30 sec.  Must remain seated while eating.",
    [90001] = "Use: Restores 2,065 health over 30 sec. Must remain seated while eating. If you spend at least 10 sec eating, you will become well fed and gain 20 Strength for 15 min. Additionally, experience gained from kills is increased by 5%.",
    [13813] = "Use: Restores 4240 mana over 30 sec.  Must remain seated while drinking. Also increases your Spirit by 10 for 10 min.",
    [12217] = "Use: Occasionally belch flame at enemies struck in melee for the next 10 min.",
    [11951] = "Use: Restores 875 to 1125 health. (2 Min Cooldown)",
}
local snap = ns.GetBagSnapshot()
for id in pairs(TIP) do snap[id] = 5 end
snap[90002] = 5 -- tooltip sin cargar
C_Item.GetItemInfoInstant = function() return 0, "", "", "", 0, 0, 5 end
C_TooltipInfo = { GetItemByID = function(id)
    local l = { { leftText = "Item" .. id } }
    if TIP[id] then l[2] = { leftText = TIP[id] } end
    return { lines = l }
end }
ns.GetItemName = function(id) return "item" .. id end
ns.FullUpdate = function() end
ns.cdb = { favorites = {}, endgame = { tracked = {}, ignored = {} } }
for _, eg in ipairs({ false, true }) do
    local m = eg and "End Game: " or "Leveling: "
    ns.IsEndgame = function() return eg end
    ns.PresetShown = function() return {} end
    local function ids(all)
        local list, hidden = ns:GetBagFoods(all)
        local set = {}
        for _, f in ipairs(list) do set[f.id] = true end
        return set, #list, hidden
    end
    ns.cdb.showPlainFood = nil
    local _, n, h = ids()
    check(n == 7 and h == 0, m .. "por defecto se muestra todo")
    ns:SetShowPlainFood(false)
    local set, n2, h2 = ids()
    check(not set[8079] and not set[8952] and h2 == 2, m .. "oculta agua y comida normales")
    check(set[90001] and set[13813], m .. "conserva las que dan estadística o XP")
    check(set[12217] and set[11951], m .. "conserva las de otro efecto")
    check(set[90002], m .. "tooltip sin cargar: se muestra")
    local _, n3 = ids(true)
    check(n3 == 7, m .. "la lista de comida preferida las incluye")
    ns:SetShowPlainFood(true)
    check(select(2, ids()) == 7, m .. "al volver a mostrar, aparecen")
end
-- tooltip a medio cargar: la frase de Well Fed llega después
TIP[90003] = "Use: Restores 552 health over 24 sec.  Must remain seated while eating."
ns:IsPlainFood(90003)
TIP[90003] = TIP[90003] .. " If you spend at least 10 sec eating you will become well fed and gain 6 Stamina for 15 min."
check(not ns:IsPlainFood(90003), "Well Fed que carga tarde: deja de contar como normal")
print(ok_all and "PLAINFOOD OK" or "PLAINFOOD FAILED")
