-- Predeterminados por spec (End Game): los consumibles recomendados para cada clase/spec,
-- según la guía de consumibles de WoW Forever. El jugador elige la spec a mano (clic derecho
-- en el ícono de Consumibles): las builds híbridas hacen poco fiable adivinarla.
--
--   tier 1 = Casual (lo básico: comida, venenos)
--   tier 2 = Gamer (+ elixires principales)
--   tier 3 = Hardcore (+ lo más caro y frasco)
--   kind   = "food" (grilla de comida) o "cons" (consumibles)
--
-- Pociones, runas y componentes no van: duran poco o no son buffs (CampXP vigila 15 min o más).
-- IDs verificados en wowhead.com/forever (nov 2026).
local ADDON, ns = ...
local L = ns.L

-- Alternativas (alts): otra opción para el mismo lugar (otra comida, otro frasco, Grizzly en vez de Mongoose).
-- Se ven en la grilla igual que las demás, pero basta con una: no suman al contador ni se piden comprar.
-- Opcionales (O): ayudas extra de la guía (ron, piedras, Blasted Lands...). Se ven, no se exigen.
local function F(id, alts) return { id = id, tier = 1, kind = "food", alts = alts } end
local function C(id, tier, alts) return { id = id, tier = tier, kind = "cons", alts = alts } end
local function O(id, tier, kind) return { id = id, tier = tier, kind = kind or "cons", opt = true } end

-- Ítems: comidas
local SAGES_TEA, SMOOTHIE, RAPTOR = 249870, 249876, 250075          -- sanación, Spi, Int
local PAMPLONA, HACHEE = 250066, 250067                             -- Int
local TURTLE_STEW, CLAM = 250068, 250081                            -- Sta
local FLANK, SWIFTSTRIKE, SUNSCALE = 250069, 250072, 13932          -- Agi, Agi, AP
local DUMPLINGS, BRUSCITTI, STAG = 20452, 250070, 250071            -- Str
local LOBSTER, SALMON, SQUID, CHILI = 13933, 13935, 13928, 12217    -- SP, SP, crítico, Dragonbreath Chili
-- elixires, Jujus
local CLERIC, OWL, WHALE, SAGES = 250333, 250337, 250348, 250338
local LMAGEBLOOD, GMAGEBLOOD = 250340, 250341
local MONGOOSE, GRIZZLY, PHALANX, BRUTE = 13452, 250351, 250329, 13453
local GSTRENGTH, JUJU_POWER, GAGILITY, GINTELLECT, FEROCITY = 9206, 12451, 9187, 9179, 250350
local FIREWATER, DISTILLED, JUJU_MIGHT = 12820, 246948, 12460
local HOLY, NATURE, GARCANE, SHADOW, FIRE = 21546, 250343, 13454, 9264, 6373
local ARTHAS, TROLL, MINOR_FORCE, GFORTITUDE, GDEFENSE = 9088, 3826, 247755, 250335, 13445
-- Los pergaminos no van: Mongoose y Grizzly los anulan. Juju Power (+30) supera a Grizzly (+25)
-- y los de Blasted Lands (+25, uno a la vez) se acumulan con todo
local SCORPOK, ROIDS, CORTEX, GIZZARD, LUNG = 8412, 8410, 8423, 8424, 8411
local RUMSEY, KREEG = 21151, 18284
-- frascos (los Natural solo sirven en Hyjal y Barrow Deeps, salvo su Aguante)
local TITANS, WISDOM, SUPREME = 13510, 13511, 13512
local N_ACCURACY, N_AGGRESSION, N_PRECISION, N_SWIFTNESS = 274273, 274274, 274275, 274276
-- arma
local INSTANT6, SHADOW_OIL, WIZARD_OIL, LMANA_OIL, BMANA_OIL = 8928, 3824, 20750, 20747, 20748
local ELEMENTAL, DENSE_SHARP, DENSE_WEIGHT = 18262, 12404, 12643

-- Fuente: guías por clase de Icy Veins para WoW Forever (Guerrero, Pícaro, Mago, Sacerdote, Druida,
-- Chamán Mejora, Paladín Retribución, Cazador, Brujo). Sin guía revisada aún: Paladín Protección,
-- Sacerdote Sombras, Chamán Elemental, Druida Equilibrio
local HEALER = { F(SAGES_TEA, { SMOOTHIE, RAPTOR }), C(CLERIC, 2), C(OWL, 2), C(GMAGEBLOOD, 2), C(WHALE, 2, { SAGES }),
                 O(LMANA_OIL, 2), C(WISDOM, 3), O(GIZZARD, 3), O(KREEG, 3), O(RUMSEY, 3) }
local CASTER = function(power) return { F(LOBSTER, { SALMON }), C(power, 2), C(GARCANE, 2), C(SUPREME, 3) } end
local WARLOCK = function(extra)
    local items = { F(SALMON, { LOBSTER }), C(SHADOW, 2), C(GARCANE, 2), C(OWL, 2), C(WIZARD_OIL, 2),
                    O(PHALANX, 2), O(GFORTITUDE, 2), O(GDEFENSE, 2), -- Phalanx ya incluye las otras dos
                    C(GMAGEBLOOD, 3), C(SUPREME, 3), O(RUMSEY, 3), O(KREEG, 3) }
    if extra then table.insert(items, 3, extra) end
    return items
end

ns.PRESETS = {
    HUNTER = {
        { key = "all", name = L["All specs"],
          items = { F(SWIFTSTRIKE, { FLANK }), C(MONGOOSE, 2, { GAGILITY }), C(GINTELLECT, 2),
                    C(DISTILLED, 2, { FIREWATER, JUJU_MIGHT }), C(GMAGEBLOOD, 2, { LMAGEBLOOD }), O(PHALANX, 2),
                    O(SHADOW_OIL, 2), O(DENSE_SHARP, 2), O(BMANA_OIL, 2), -- solo si peleas cuerpo a cuerpo (o por el maná)
                    -- la guía pide Ferocity junto con Mongoose y Greater Strength, pero ahí no suma nada: va como alternativa
                    C(GSTRENGTH, 3, { JUJU_POWER, FEROCITY }), C(SCORPOK, 3, { ROIDS, CORTEX, LUNG, GIZZARD }),
                    C(WISDOM, 3, { TITANS, N_SWIFTNESS }), O(RUMSEY, 3) } },
    },
    PALADIN = {
        { key = "holy", name = L["Holy"], items = HEALER },
        { key = "prot", name = L["Protection"],
          items = { F(TURTLE_STEW, { CLAM }), C(PHALANX, 2), C(TITANS, 3, { N_PRECISION, N_ACCURACY, N_AGGRESSION }) } },
        { key = "ret", name = L["Retribution"],
          items = { F(SALMON, { LOBSTER, BRUSCITTI, STAG }),
                    C(MONGOOSE, 2, { GRIZZLY }), C(HOLY, 2), C(GARCANE, 2), C(GSTRENGTH, 2, { JUJU_POWER, GAGILITY }),
                    C(FIREWATER, 2, { DISTILLED, JUJU_MIGHT }), C(PHALANX, 2), C(SHADOW_OIL, 2, { WIZARD_OIL }),
                    C(GMAGEBLOOD, 3), C(ROIDS, 3, { SCORPOK, CORTEX, LUNG, GIZZARD }),
                    C(SUPREME, 3, { N_PRECISION, N_SWIFTNESS }), O(RUMSEY, 3), O(KREEG, 3) } },
    },
    SHAMAN = {
        { key = "resto", name = L["Restoration"], items = HEALER },
        { key = "enh", name = L["Enhancement"],
          items = { F(SQUID, { DUMPLINGS, STAG, BRUSCITTI, RAPTOR, PAMPLONA, HACHEE }), O(CHILI, 2, "food"),
                    C(MONGOOSE, 2, { GRIZZLY }), C(GSTRENGTH, 2, { JUJU_POWER }), C(FIREWATER, 2, { DISTILLED, JUJU_MIGHT }),
                    C(SHADOW_OIL, 2, { WIZARD_OIL, LMANA_OIL }), O(LMAGEBLOOD, 2), O(GMAGEBLOOD, 3),
                    C(ROIDS, 3), C(SUPREME, 3, { N_PRECISION, N_ACCURACY, N_AGGRESSION, TITANS }) } },
        { key = "ele", name = L["Elemental"], items = CASTER(NATURE) },
    },
    WARRIOR = {
        { key = "prot", name = L["Protection"],
          items = { F(TURTLE_STEW, { CLAM, DUMPLINGS }), O(CHILI, 2, "food"), C(PHALANX, 2),
                    C(BRUTE, 2, { GSTRENGTH, JUJU_POWER }), O(MONGOOSE, 2), O(FIREWATER, 2), O(DISTILLED, 2), O(JUJU_MIGHT, 2),
                    O(ARTHAS, 2), O(TROLL, 2), O(ELEMENTAL, 2), O(DENSE_SHARP, 2), O(DENSE_WEIGHT, 2),
                    C(TITANS, 3, { N_PRECISION, N_ACCURACY, N_AGGRESSION }), O(LUNG, 3), O(SCORPOK, 3), O(ROIDS, 3), O(RUMSEY, 3) } },
        { key = "dps", name = L["Arms / Fury"],
          items = { F(DUMPLINGS, { BRUSCITTI, STAG }), O(CHILI, 2, "food"), C(GRIZZLY, 2, { MONGOOSE }),
                    C(FIREWATER, 2, { DISTILLED, JUJU_MIGHT }), O(ELEMENTAL, 2), O(DENSE_SHARP, 2), O(DENSE_WEIGHT, 2),
                    C(JUJU_POWER, 3, { GSTRENGTH }), C(TITANS, 3, { N_PRECISION }), O(SCORPOK, 3), O(ROIDS, 3), O(RUMSEY, 3) } },
    },
    MAGE = {
        { key = "all", name = L["All specs"],
          items = { F(LOBSTER, { SALMON, RAPTOR, SMOOTHIE, SQUID }), C(OWL, 2), C(GARCANE, 2), O(WIZARD_OIL, 2),
                    C(SUPREME, 3), O(CORTEX, 3) } },
    },
    DRUID = {
        { key = "resto", name = L["Restoration"], items = HEALER },
        { key = "bear", name = L["Bear (tank)"],
          items = { F(TURTLE_STEW, { CLAM, FLANK, SWIFTSTRIKE, BRUSCITTI, STAG }), C(PHALANX, 2), C(MONGOOSE, 2),
                    C(GSTRENGTH, 2, { JUJU_POWER }), O(FIREWATER, 2), O(DISTILLED, 2), O(JUJU_MIGHT, 2), O(ARTHAS, 2), O(ELEMENTAL, 2),
                    C(TITANS, 3, { N_PRECISION }), O(LUNG, 3), O(SCORPOK, 3), O(ROIDS, 3), O(RUMSEY, 3) } },
        { key = "cat", name = L["Cat"],
          items = { F(FLANK, { SWIFTSTRIKE, BRUSCITTI, STAG }), C(MONGOOSE, 2), C(GSTRENGTH, 2, { JUJU_POWER }),
                    C(FIREWATER, 2, { DISTILLED, JUJU_MIGHT }), C(PHALANX, 2), O(DENSE_SHARP, 2), O(DENSE_WEIGHT, 2),
                    C(GMAGEBLOOD, 3), C(TITANS, 3, { N_AGGRESSION, N_PRECISION }), O(SCORPOK, 3), O(ROIDS, 3), O(RUMSEY, 3) } },
        { key = "balance", name = L["Balance"], items = CASTER(NATURE) },
    },
    PRIEST = {
        { key = "holy", name = L["Holy / Discipline"], items = HEALER },
        { key = "shadow", name = L["Shadow"], items = CASTER(SHADOW) },
    },
    WARLOCK = {
        -- la clave "all" se mantiene: es la que ya tienen guardada los brujos de versiones anteriores
        { key = "all", name = L["Affliction / Demonology"], items = WARLOCK() },
        { key = "destro", name = L["Destruction"], items = WARLOCK(C(FIRE, 2)) }, -- Shadow Power también le sirve (guía)
    },
    ROGUE = {
        { key = "all", name = L["All specs"],
          items = { F(FLANK, { SWIFTSTRIKE, SUNSCALE }), O(CHILI, 2, "food"), C(INSTANT6, 1), C(MONGOOSE, 2),
                    C(FIREWATER, 2, { DISTILLED, JUJU_MIGHT }), O(GRIZZLY, 2), O(GSTRENGTH, 2), O(JUJU_POWER, 2), O(PHALANX, 2),
                    O(MINOR_FORCE, 2), O(DENSE_SHARP, 2), O(DENSE_WEIGHT, 2),
                    C(SCORPOK, 3, { ROIDS }), C(TITANS, 3, { N_PRECISION }), O(RUMSEY, 3) } },
    },
}

ns.PRESET_TIERS = {
    { tier = 1, name = L["Casual"], desc = L["the basics"] },
    { tier = 2, name = L["Gamer"], desc = L["+ the main elixirs"] },
    { tier = 3, name = L["Hardcore"], desc = L["everything + flask"] },
}

local function Settings()
    local eg = ns.cdb and ns.cdb.endgame
    if not eg then return {} end
    eg.preset = eg.preset or { tier = 2 }
    return eg.preset
end

-- Specs de la clase del personaje
function ns:PresetSpecs()
    local _, class = UnitClass("player")
    return ns.PRESETS[class or ""] or {}
end

-- Spec activa (solo en End Game) o nil
function ns:ActivePreset()
    if not self:IsEndgame() then return nil end
    local key = Settings().spec
    if not key then return nil end
    for _, s in ipairs(self:PresetSpecs()) do
        if s.key == key then return s end
    end
end

function ns:PresetTier() return Settings().tier or 2 end

function ns:SetPreset(spec, tier)
    local st = Settings()
    if spec ~= nil then st.spec = (spec ~= false) and spec or nil end
    if tier then st.tier = tier end
    self:FullUpdate()
    if self.Display and self.Display.picker and self.Display.picker:IsShown() and not InCombatLockdown() then
        self.Display:BuildPicker()
    end
end

-- Nivel mínimo del ítem (nil si aún no cargó)
local function MinLevel(id)
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local ok, _, _, _, _, minLevel = pcall(fn, id)
    if ok then return minLevel end
end

local function Usable(id)
    local need = MinLevel(id)
    return not need or need <= (UnitLevel("player") or 60)
end

-- Recomendados del predeterminado activo de un tipo ("food" / "cons"), en orden, que el personaje puede usar:
-- los que se vigilan, cuentan y se piden comprar (sin alternativas ni opcionales)
function ns:PresetItems(kind)
    local spec = self:ActivePreset()
    if not spec then return {} end
    local tier, out = self:PresetTier(), {}
    for _, e in ipairs(spec.items) do
        if e.kind == kind and not e.opt and e.tier <= tier and Usable(e.id) then out[#out + 1] = e.id end
    end
    return out
end

-- Todo lo que muestra la grilla: recomendados, sus alternativas y los opcionales, en orden y sin repetir
function ns:PresetShown(kind)
    local spec = self:ActivePreset()
    if not spec then return {} end
    local tier, out, seen = self:PresetTier(), {}, {}
    local function Add(id)
        if not seen[id] and Usable(id) then seen[id] = true; out[#out + 1] = id end
    end
    for _, e in ipairs(spec.items) do
        if e.kind == kind and e.tier <= tier then
            Add(e.id)
            for _, id in ipairs(e.alts or {}) do Add(id) end
        end
    end
    return out
end

-- Alternativas de cada recomendado: { [id] = { id, ... } }
function ns:PresetAlts(kind)
    local spec, map = self:ActivePreset(), {}
    if not spec then return map end
    local tier = self:PresetTier()
    for _, e in ipairs(spec.items) do
        if e.kind == kind and e.alts and e.tier <= tier then map[e.id] = e.alts end
    end
    return map
end

-- Conjunto {id = true} del predeterminado activo
function ns:PresetSet(kind)
    local set = {}
    for _, id in ipairs(self:PresetItems(kind)) do set[id] = true end
    return set
end

------------------------------------------------------------------------------
-- Buscar en la casa de subastas (Auctionator si está; si no, la del juego)
------------------------------------------------------------------------------
function ns:AuctionOpen()
    return (AuctionFrame and AuctionFrame:IsShown()) or (AuctionHouseFrame and AuctionHouseFrame:IsShown()) or false
end

function ns:SearchAuction(id)
    local name = ns.GetItemName(id)
    if not name then return end
    if not self:AuctionOpen() then
        self.Print(format(L["Open the Auction House to search for %s."], name))
        return
    end
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    if api and api.MultiSearchExact and pcall(api.MultiSearchExact, ADDON, { name }) then return end
    if AuctionFrame and AuctionFrame:IsShown() and BrowseName then
        if AuctionFrameTab1 and AuctionFrameTab_OnClick then pcall(AuctionFrameTab_OnClick, AuctionFrameTab1) end
        BrowseName:SetText(name)
        if AuctionFrameBrowse_Search then pcall(AuctionFrameBrowse_Search) end
        return
    end
    local bar = AuctionHouseFrame and AuctionHouseFrame.SearchBar
    if bar and bar.SearchBox then
        bar.SearchBox:SetText(name)
        if bar.StartSearch then pcall(bar.StartSearch, bar) end
    end
end
