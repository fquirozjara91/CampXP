-- Recordatorio de comida XP al grupo
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local P = ns.partyReminder
local sent, combat, lock, group, kind, endgame, maxed = {}, false, false, true, "party", false, false
local clock = 100000
GetTime = function() return clock end
time = function() return clock end
math.random = function() return 0.5 end
InCombatLockdown = function() return combat end
UnitAffectingCombat, UnitIsDeadOrGhost, UnitIsAFK = InCombatLockdown, function() return false end, function() return false end
IsInRaid = function() return false end
local reason
ns.SuppressReason = function() return reason end
LE_PARTY_CATEGORY_INSTANCE = 2
IsInGroup = function(cat) return cat == nil and group end
IsInInstance = function() return kind ~= "none", kind end
C_Secrets = { ShouldAurasBeSecret = function() return false end }
C_ChatInfo = { InChatMessagingLockdown = function() return lock end,
               SendChatMessage = function(t, ch) sent[#sent + 1] = ch .. ":" .. t end }
ns.IsEndgame = function() return endgame end
ns.IsMaxLevel = function() return maxed end
ns.Print = function() end
local food = { active = false, remaining = 0 }
local expires = 0
local function step(sec) -- 1 paso por segundo
    for _ = 1, sec do
        clock = clock + 1
        food.remaining = food.active and expires - clock or 0
        if food.remaining <= 0 then food.active = false end
        ns:PartyFoodStep()
    end
end
local function eat(sec) food.active = true; expires = clock + sec end
local function fresh(cfg)
    kind = "none"; reason = nil; for k in pairs(P) do P[k] = nil end
    ns.cdb = cfg or { partyFood = true, partyFoodExpMin = 2, partyFoodMissMin = 1 }; ns.state = { food = food }
    combat, lock, group, endgame, maxed, food.active = false, false, true, false, false, false
    step(1); sent = {}; kind = "party"
end

fresh(); step(30)
check(#sent == 1 and sent[1] == "PARTY:[CampXP] XP Food reminder", "avisa una vez al entrar")
step(3000)
check(#sent == 1, "sin comer nunca: no insiste")

fresh(); eat(1800); step(1650)
check(#sent == 1, "con comida puesta: solo el de entrada")
step(60)
check(#sent == 2, "avisa al quedar por vencer")
step(600)
check(#sent == 2, "al vencer no repite")
eat(900); step(900)
check(#sent == 3, "tras comer otra vez, vuelve a avisar")

fresh(); eat(300); step(400)
check(#sent == 1, "se acaba antes de 10 min: espera")
step(300)
check(#sent == 2, "y avisa al cumplirse los 10 min")
fresh(); eat(300); step(400); eat(1800); step(400)
check(#sent == 1, "si comiste mientras esperaba, no avisa")

fresh(); combat = true; step(60)
check(#sent == 0, "en combate no escribe")
combat = false; step(3)
check(#sent == 0, "espera unos segundos al salir de combate")
step(5)
check(#sent == 1, "y después avisa")
fresh(); combat = true; step(60); combat = false; step(6)
check(#sent == 0, "tras el combate: espera al azar")
ns:PartyFoodHeard("[CampXP] Hola"); step(60)
check(#sent == 0, "y si otro CampXP avisa en ese rato, calla")
fresh(); eat(300); step(613)
check(#sent == 1, "al cumplirse los 10 min: espera al azar")
ns:PartyFoodHeard("[CampXP] Hola"); step(500)
check(#sent == 1, "y calla si otro avisa primero")
fresh(); lock = true; step(60)
check(#sent == 0, "chat bloqueado por el juego: espera")

fresh(); step(5); ns:PartyFoodHeard("[CampXP] Recordatorio de Comida XP"); step(60)
check(#sent == 0, "otro CampXP ya avisó")
fresh(); step(5); ns:PartyFoodHeard("hola"); step(60)
check(#sent == 1, "un mensaje cualquiera no cuenta")

fresh(); group = false; step(60)
check(#sent == 0, "sin grupo no escribe")
for _, k in ipairs({ "raid", "pvp", "none" }) do
    fresh(); kind = k; step(60)
    check(#sent == 0, "no avisa en: " .. k)
end
fresh(); endgame = true; step(60)
check(#sent == 0, "End Game: nada")
fresh(); maxed = true; step(60)
check(#sent == 0, "nivel máximo: nada")
fresh({ partyFood = false, partyFoodExpMin = 2, partyFoodMissMin = 1 }); step(60)
check(#sent == 0, "desactivado: nada")
fresh(); P.reloaded = true; step(60)
check(#sent == 0, "/reload dentro de la mazmorra no cuenta como entrar")

fresh(); kind = "none"; P.reloaded = true; step(20); kind = "party"; step(60)
check(#sent == 1, "conectarse fuera y entrar después: avisa")

-- cuándo avisar (en mazmorra)
local function cfg(when, exp, miss, world)
    return { partyFood = not world, partyFoodWorld = world, partyFoodWhen = when, partyFoodExpMin = exp, partyFoodMissMin = miss }
end
fresh(cfg("missing", 2, 3)); eat(1200); step(1190)
check(#sent == 1, "sin buff: no avisa mientras dura")
step(150)
check(#sent == 1, "sin buff: espera el tiempo elegido")
step(60)
check(#sent == 2, "sin buff: avisa a los 3 min")
step(3000)
check(#sent == 2, "sin buff: una sola vez")
fresh(cfg("both", 5, 1)); eat(1800); step(1490)
check(#sent == 1, "ambos: aún no")
step(20)
check(#sent == 2, "ambos: avisa con 5 min restantes")
step(800)
check(#sent == 3, "ambos: y otra vez sin buff, pasados los 10 min")

-- fuera de mazmorras
local function world(c) fresh(c); kind = "none" end
world(); eat(300); step(900)
check(#sent == 0, "fuera: apagado por defecto")
world(cfg("expiring", 2, 1, true)); step(300)
check(#sent == 0, "fuera, por acabarse: sin buff no avisa")
eat(600); step(470)
check(#sent == 0, "fuera: no avisa antes de tiempo")
step(30)
check(#sent == 1 and sent[1]:find("^PARTY:"), "fuera: avisa con 2 min restantes")
world(cfg("missing", 2, 1, true)); step(100)
check(#sent == 1, "fuera, sin buff: avisa")
world(cfg("missing", 2, 1, true)); reason = "resting"; step(300)
check(#sent == 0, "fuera: en ciudad espera")
reason = nil; step(5)
check(#sent == 1, "fuera: al salir de la ciudad avisa")
world(cfg("missing", 2, 1, true)); group = false; step(300)
check(#sent == 0, "fuera: sin grupo nada")
group = true; step(30)
check(#sent == 0, "fuera: el tiempo cuenta desde que hay grupo")
step(60)
check(#sent == 1, "fuera: y después avisa")
fresh(cfg("both", 2, 1, true)); step(300)
check(#sent == 0, "solo fuera activado: en mazmorra nada")

ns:SetPartyFoodText("  Coman |cffff0000algo\n ")
check(ns:PartyFoodText() == "Coman cffff0000algo", "texto propio sin códigos")
ns:SetPartyFoodText("[CampXP] Hola")
check(ns:PartyFoodText() == "Hola", "sin prefijo repetido")
ns:SetPartyFoodText("")
check(ns:PartyFoodText() == "XP Food reminder", "vacío: vuelve al de siempre")
print(ok_all and "PARTYFOOD OK" or "PARTYFOOD FAILED")
