-- Recordatorio de comida XP por el chat del grupo: solo Leveling, en mazmorra y fuera de combate.
-- Avisa al entrar y cuando tu comida XP se acaba o está por vencer.
local ADDON, ns = ...
local L = ns.L
local Bool = ns.Bool
local isSecret = issecretvalue or function() return false end

local PREFIX = "[CampXP] "   -- fijo: así se reconocen entre sí los CampXP del grupo
local MIN_GAP = 10 * 60      -- mínimo entre avisos en el grupo (propios o de otro CampXP)
local ENTER_MAX = 5 * 60     -- el aviso de entrada se descarta si no pudo salir en este tiempo
local CALM = 4               -- segundos fuera de combate antes de escribir (auras ya releídas)
ns.PARTY_TEXT_MAX = 120

local P = {}                 -- estado: inside, startAt, enter, food, foodDone, seenFed, calmAt, reloaded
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

local function InDungeon()
    if not IsInInstance then return false end
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or isSecret(inside) or isSecret(kind) then return P.inside or false end
    return (inside and kind == "party") and true or false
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

-- El grupo ya fue avisado (por ti o por otro CampXP)
local function Reminded()
    ns.cdb.partyFoodAt = time()
    P.enter, P.food = nil, nil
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

function ns:PartyFoodStep()
    local now = GetTime()
    if not self.cdb.partyFood or self:IsEndgame() or self:IsMaxLevel() or not InDungeon() then
        P.inside, P.enter, P.food, P.foodDone, P.calmAt = nil, nil, nil, nil, nil
        P.seenFed, P.reloaded = nil, nil -- conectarse fuera y entrar después sí cuenta como entrar
        return
    end
    if not P.inside then
        P.inside = true
        -- unos segundos para que carguen grupo y buffs, con un poco de azar para que
        -- dos CampXP no escriban a la vez; tras un /reload dentro no cuenta como entrar
        P.startAt = now + 6 + math.random() * 6
        P.enter = not P.reloaded and now or nil
    end
    P.reloaded = nil
    if now < P.startAt then return end
    if not Quiet() then P.calmAt = nil return end
    P.calmAt = P.calmAt or now + CALM
    if now < P.calmAt then return end

    -- comida: un aviso por cada vez que se acaba (vuelve a contar al comer de nuevo)
    local s = self.state.food
    local fed = s and s.active and (s.remaining or 0) > (self.cdb.warnSec or 0)
    if fed then
        P.food, P.foodDone, P.seenFed = nil, nil, true
    elseif not P.foodDone then
        P.foodDone = true
        -- entrar sin comida ya lo cubre el aviso de entrada
        if P.seenFed then P.food = now + math.random() * 4 end
        P.seenFed = nil
    end

    if P.enter and now - P.enter > ENTER_MAX then P.enter = nil end
    if not P.enter and not (P.food and now >= P.food) then return end
    local ago = time() - (self.cdb.partyFoodAt or 0)
    if ago >= 0 and ago < MIN_GAP then
        P.enter = nil -- el grupo ya lo sabe; el de comida espera su turno si sigues sin comer
        return
    end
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
