-- Recordatorio de comida XP por el chat del grupo: solo Leveling y fuera de combate.
-- En mazmorras (activado) avisa al entrar; en mazmorras y, si se activa, también fuera de ellas,
-- avisa cuando tu comida XP está por acabarse, cuando no la tienes o en ambos casos.
local ADDON, ns = ...
local L = ns.L
local Bool = ns.Bool
local isSecret = issecretvalue or function() return false end

local PREFIX = "[CampXP] "   -- fijo: así se reconocen entre sí los CampXP del grupo
local MIN_GAP = 10 * 60      -- mínimo entre avisos en el grupo (propios o de otro CampXP)
local ENTER_MAX = 5 * 60     -- el aviso de entrada se descarta si no pudo salir en este tiempo
local CALM = 4               -- segundos fuera de combate antes de escribir (auras ya releídas)
local SPREAD = 6             -- espera al azar justo antes de escribir
ns.PARTY_TEXT_MAX = 120

-- estado: place, startAt, enter, calmAt, sendAt, reloaded; comida: due (aviso pendiente),
-- expDone/missDone (ya avisado en esta falta de comida), missSince (desde cuándo falta)
local P = {}
ns.partyReminder = P

function ns:PartyFoodText()
    local t = self.cdb.partyFoodText
    return (t and t ~= "") and t or L["XP Food reminder"]
end

-- Sin "|" (códigos de color/enlace: el juego rechaza el mensaje) ni saltos de línea
function ns:SetPartyFoodText(text)
    text = (text or ""):gsub("[|%c]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text:sub(1, #PREFIX) == PREFIX then text = text:sub(#PREFIX + 1) end
    self.cdb.partyFoodText = (text ~= "" and text ~= L["XP Food reminder"]) and text or nil
end

-- "dungeon", "world" (mundo abierto, con grupo) o nil = aquí no se avisa
local function Place()
    if not IsInInstance then return nil end
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or isSecret(inside) or isSecret(kind) then return P.place end
    if inside then
        return kind == "party" and ns.cdb.partyFood and "dungeon" or nil
    end
    return ns.cdb.partyFoodWorld and Bool(IsInGroup) and not Bool(IsInRaid) and "world" or nil
end

-- Canal del grupo; nil = sin grupo (o en banda)
local function Channel()
    if Bool(IsInRaid) then return nil end
    if LE_PARTY_CATEGORY_INSTANCE and Bool(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if Bool(IsInGroup) then return "PARTY" end
end

-- ¿Se puede escribir ahora? El juego bloquea el chat de los addons durante las peleas de mazmorra
local function Quiet()
    return not (Bool(InCombatLockdown) or Bool(UnitAffectingCombat, "player") or Bool(UnitIsDeadOrGhost, "player")
        or Bool(UnitIsAFK, "player") or ns.AurasLocked()
        or (C_ChatInfo and Bool(C_ChatInfo.InChatMessagingLockdown)))
end

-- Comida XP: "ok", "expiring" (queda menos de lo elegido) o "missing"
local function FoodStatus()
    local s = ns.state.food
    local left = s and s.active and (s.remaining or 0) or 0
    if left <= 0 then return "missing" end
    return left <= (ns.cdb.partyFoodExpMin or 2) * 60 and "expiring" or "ok"
end

-- El grupo ya fue avisado (por ti o por otro CampXP): lo que falta ahora cuenta como dicho
local function Reminded()
    ns.cdb.partyFoodAt = time()
    P.enter, P.due = nil, nil
    local st = FoodStatus()
    if st == "expiring" then P.expDone = true elseif st == "missing" then P.missDone = true end
end

local function Send(channel)
    local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    if not send then return end
    Reminded() -- antes de enviar: pase lo que pase, no se insiste
    pcall(send, PREFIX .. ns:PartyFoodText(), channel)
    if not ns.cdb.partyFoodTold then
        ns.cdb.partyFoodTold = true
        ns.Print(L["Your party was reminded about XP food. Turn it off in /cxp > Notifications."])
    end
end

-- ¿Toca avisar por tu comida? Una vez por cada situación elegida; al comer vuelve a contar
local function CheckFood(now)
    local when = ns.cdb.partyFoodWhen or "expiring"
    local st = FoodStatus()
    if st ~= "missing" then P.missSince, P.missDone = nil, nil end
    if st == "ok" then
        P.expDone, P.due = nil, nil
    elseif st == "expiring" then
        if not P.expDone and when ~= "missing" then
            P.expDone, P.due = true, P.due or now + math.random() * 4
        end
    else
        P.missSince = P.missSince or now
        if not P.missDone and when ~= "expiring" and now - P.missSince >= (ns.cdb.partyFoodMissMin or 1) * 60 then
            P.missDone, P.due = true, P.due or now + math.random() * 4
        end
    end
end

function ns:PartyFoodStep()
    local now = GetTime()
    local place = not self:IsEndgame() and not self:IsMaxLevel() and Place() or nil
    if not place then
        -- "reloaded" también: conectarse fuera y entrar después sí cuenta como entrar
        for k in pairs(P) do P[k] = nil end
        return
    end
    if place ~= P.place then
        P.place = place
        -- unos segundos para que carguen grupo y buffs, con un poco de azar para que
        -- dos CampXP no escriban a la vez; tras un /reload dentro no cuenta como entrar
        P.startAt = now + 6 + math.random() * 6
        P.enter = place == "dungeon" and not P.reloaded and now or nil
    end
    P.reloaded = nil
    local sendAt = P.sendAt
    P.sendAt = nil -- si algo impide escribir, la espera al azar se sortea de nuevo
    if now < P.startAt then return end
    if not Quiet() then P.calmAt = nil return end
    P.calmAt = P.calmAt or now + CALM
    if now < P.calmAt then return end

    CheckFood(now)
    if P.enter and now - P.enter > ENTER_MAX then P.enter = nil end
    if not P.enter and not (P.due and now >= P.due) then return end
    -- fuera de mazmorras se respeta "No avisar cuando..." (ciudad, montura...): espera a que pase
    if place == "world" and self:SuppressReason() then return end
    local ago = time() - (self.cdb.partyFoodAt or 0)
    if ago >= 0 and ago < MIN_GAP then
        P.enter = nil -- el grupo ya lo sabe; el de comida espera su turno si sigues sin comer
        return
    end
    -- el fin del combate o de los 10 min libera a la vez a todos los CampXP del grupo:
    -- cada uno espera un rato distinto y, si oye a otro, ya no escribe
    P.sendAt = sendAt or now + math.random() * SPREAD
    if now < P.sendAt then return end
    local channel = Channel()
    if channel then Send(channel) end
end

-- Otro CampXP del grupo ya avisó
function ns:PartyFoodHeard(text)
    if text == nil or isSecret(text) or type(text) ~= "string" then return end
    if text:sub(1, #PREFIX) == PREFIX then Reminded() end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
for _, e in ipairs({ "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event, a, b)
    if event == "PLAYER_LOGIN" then
        C_Timer.NewTicker(1, function() ns:PartyFoodStep() end)
    elseif event == "PLAYER_ENTERING_WORLD" then
        if a or b then P.reloaded = true end -- login o /reload (no es una entrada a la mazmorra)
        P.calmAt = nil                       -- pantalla de carga: las auras llegan con retraso
    elseif ns.cdb then
        ns:PartyFoodHeard(a)
    end
end)
