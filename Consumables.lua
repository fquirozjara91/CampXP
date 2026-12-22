-- Registro de consumibles: grupos de buffs que NO se acumulan entre sí.
-- Dentro de un grupo queda solo el mayor; grupos distintos sí se acumulan.
--
--   items     = IDs de ítems del grupo
--   covers    = IDs de buffs que ocupan el mismo lugar: los de clase (todos los rangos) y los elixires
--               combinados que dan igual o más que lo mejor del grupo (Phalanx > Greater Defense).
--               Si los tienes, usar el consumible no sirve > no se avisa
--   above     = ítems del grupo que superan a sus covers: si vigilas uno, el grupo no queda cubierto
--   coversAll = lista de claves de otros grupos (cuentan sus covers) o de listas de buffs:
--               queda cubierto solo si hay uno de CADA uno (elixires de dos estadísticas)
--   confirmed = probado en WoW Forever (el resto viene de guías de Classic)
--   label     = nombre del grupo (si falta, se usa el nombre del ítem que tengas)
--   auras     = IDs del buff que deja (cuando no es el mismo que el hechizo "Usar")
--   optional  = no se vigila solo: el jugador lo marca si lo quiere
--   food      = es comida: va en la grilla de comida (con "Vigilar este buff" en su menú), no en la de consumibles
--
-- Fuentes: guías de consumibles por clase (Icy Veins, Method, Wowhead Classic),
-- lista de consumibles de WoW Forever (Method) y pruebas en el juego.
-- IDs de Forever verificados en wowhead.com/forever (nov 2026).
-- (Flask of Petrification no va: es una poción de 1 min)
-- Lo que no esté aquí (ítems nuevos de Forever) se sigue detectando solo.
-- /cxp db revisa este registro contra los datos del juego.
local ADDON, ns = ...
local L = ns.L

ns.CONS_DB = {
    ------------------------------------------------------------------ Una estadística
    -- Regla de Forever (FAQ de consumibles de Icy Veins): la misma estadística de dos consumibles
    -- que no son de clase (elixir, Juju, pergamino) no se acumula, queda la mayor; y los pergaminos
    -- ya no se acumulan con los elixires. Un buff de clase de la misma estadística también la anula.
    -- Excepciones que sí se acumulan con todo: comida, Blasted Lands y alcohol.
    -- Los elixires combinados (Grizzly, Mongoose, Owl...) van aparte: su otra parte (crítico) sí suma.
    -- Pero sí anulan al elixir simple de la misma estadística: van en sus "covers" (cantidades de
    -- wowhead.com/forever: Mongoose, Cunning, Owl, Grizzly, Whale y Sages +25; Brute Force +18).
    { key = "str", label = L["Strength"], confirmed = true,
      items = { 954, 2289, 4426, 10310,          -- Scroll of Strength I-IV
                2454, 3391,                      -- Elixir of Lion's Strength, Ogre's Strength
                9206, 12451 },                   -- Elixir of Greater Strength (+25; "Elixir of Giants" en Classic), Juju Power (+30)
      covers = { 1250986 },                      -- Elixir of the Grizzly (+25 Str)
      above = { [12451] = true } },              -- Juju Power (+30) sí lo supera
    { key = "agi", confirmed = true, label = L["Agility"],
      items = { 3012, 1477, 4425, 10309,         -- Scroll of Agility I-IV
                2457, 3390, 8949,                -- Elixir of Minor / Lesser / Agility
                9187 },                          -- Elixir of Greater Agility (+25)
      covers = { 17538, 1250918 } },             -- Elixir of the Mongoose, Elixir of Cunning (+25 Agi)
    -- Scroll de Intelecto ↔ Arcane Intellect: confirmado (el mago no pudo poner uno menor)
    { key = "int", label = L["Intellect"], confirmed = true,
      items = { 955, 2290, 4419, 10308,          -- Scroll of Intellect I-IV
                3383,                            -- Elixir of Wisdom
                9179 },                          -- Elixir of Greater Intellect (+25)
      covers = { 1459, 1460, 1461, 10156, 10157, 23028, -- Arcane Intellect 1-5, Arcane Brilliance
                 1250940, 1250918 } },           -- Elixir of the Owl, Elixir of Cunning (+25 Int)
    { key = "sta", confirmed = true, label = L["Stamina"],
      items = { 1180, 1711, 4422, 10307 },       -- Scroll of Stamina I-IV
      covers = { 1243, 1244, 1245, 2791, 10937, 10938, 21562, 21564, -- PW: Fortitude 1-6, Prayer of Fortitude
                 17537 } },                      -- Elixir of Brute Force (+18 Sta; el pergamino IV da 16)
    { key = "spi", confirmed = true, label = L["Spirit"],
      items = { 1181, 1712, 4424, 10306,         -- Scroll of Spirit I-IV
                250347 },                        -- Forever: Elixir of Greater Spirit (+18)
      covers = { 14752, 14818, 14819, 27841, 27681, -- Divine Spirit 1-4, Prayer of Spirit
                 1250941, 1250981, 17535 } },    -- Elixir of Sages, Whale (+25 Spi), the Sages (+18)
    { key = "prot", confirmed = true, label = L["Armor"],
      items = { 3013, 1478, 4421, 10305,         -- Scroll of Protection I-IV (IV: +240)
                5997, 3389, 8951, 13445 },       -- Elixir of Minor Defense, –, Defense (+250), Greater Defense (+450; nombres de Forever)
      -- "It replaces separate health and Armor elixirs" (guía de guerrero tanque de Icy Veins)
      covers = { 1250920 } },                    -- Elixir of the Phalanx (+500 armadura)

    ------------------------------------------------------------------ Elixires de Classic
    { key = "agi2", label = L["Agility (elixir)"],
      items = { 13452,                           -- Mongoose (Agi + crit)
                250328 } },                      -- Forever: Elixir of Cunning (Agi + Int), "en vez de Mongoose" (guía; sin probar)
    -- Elixir of the Sages (+18 Int y +18 Spi, hechizo 17535, wowhead.com/forever): Arcane Intellect y
    -- Divine Spirit lo anulan (guía de sacerdote de Icy Veins); con uno solo, la otra mitad aún suma
    { key = "sages", items = { 13447 }, coversAll = { "int", "spi" } },
    { key = "brute", items = { 13453 } },        -- Elixir of Brute Force (Str + Sta)
    { key = "ap", confirmed = true, label = L["Attack power"],
      items = { 12460, 12820,                    -- Juju Might, Winterfall Firewater (no se acumulan)
                246948 } },                      -- Forever: Distilled Firewater (alquimia; mismo efecto que Winterfall)
    -- Forever no tiene elixir de Aguante: los de Fortitude suben la salud máxima. Rangos de la
    -- misma línea se reemplazan entre sí (comprobado con los Mageblood)
    { key = "hp", confirmed = true, label = L["Max health"],
      items = { 2458, 3825,                      -- Elixir of Minor Fortitude, Fortitude (Classic)
                250334, 250335 },                -- Forever: Elixir of Fortitude (+200), Greater Fortitude (+400)
      covers = { 1250920 } },                    -- Elixir of the Phalanx (+400 salud)
    -- Troll's Blood (salud cada 5 s): rangos de la misma línea, como los Mageblood (se asume que se reemplazan)
    { key = "regen", confirmed = true, items = { 3382, 3388, 3826, 20004 } }, -- Minor, Strong, Mighty, Major Troll's Blood
    { key = "sp", confirmed = true, label = L["Spell power"],
      items = { 9155, 13454,                     -- Arcane Elixir, Greater Arcane Elixir
                247754 } },                      -- Forever: Minor Arcane Elixir (+5)
    { key = "shadow", items = { 9264 } },        -- Elixir of Shadow Power
    { key = "fire", label = L["Fire power"],
      items = { 6373 } },                        -- Elixir of Fire Power
    -- Forever renombró Greater Firepower (21546) a Elixir of Holy Power: +40 daño Sagrado, aura "Holy Power"
    { key = "holy", items = { 21546 } },
    { key = "frost", items = { 17708 } },        -- Elixir of Frost Power
    { key = "arthas", items = { 9088 } },        -- Gift of Arthas

    ------------------------------------------------------------------ Flasks: uno a la vez
    { key = "flask", confirmed = true, label = L["Flask"],
      items = { 13510, 13511, 13512, 13513,      -- Titans, Distilled Wisdom, Supreme Power, Chromatic
                274273, 274274, 274275, 274276 } }, -- Forever: Natural Accuracy / Aggression / Precision / Swiftness

    ------------------------------------------------------------------ Blasted Lands y Zanza (se acumulan con elixires)
    -- Blasted Lands: uno a la vez, el segundo reemplaza al primero (guía de guerrero de Icy Veins
    -- para Forever y gamingcy; sin probar en el juego). Hechizos: Scorpok 10669, R.O.I.D.S. 10667,
    -- Cortex 10692, Gizzard 10693, Lung Juice 10668 (wowhead.com/forever)
    { key = "blasted", label = L["Blasted Lands"],
      items = { 8412, 8410, 8423, 8424, 8411 } }, -- Ground Scorpok Assay, R.O.I.D.S., Cerebral Cortex Compound, Gizzard Gum, Lung Juice Cocktail
    -- Zanza: "Only one type of Zanza potion may be active" (tooltip en wowhead.com/forever).
    -- En Classic tampoco se acumulan con Blasted Lands (buff-cap); sin confirmar en Forever: aparte
    { key = "zanza", label = L["Zanza"],
      items = { 20079, 20080, 20081 } },         -- Spirit / Sheen / Swiftness of Zanza

    ------------------------------------------------------------------ WoW Forever
    { key = "mageblood", confirmed = true, label = L["Mana regeneration"],
      items = { 250339, 250340, 20007, 250341 } }, -- Minor, Lesser Mageblood, Mageblood, Greater Mageblood
    -- Elixir of Ferocity (+18 Str y +18 Agi): no suma nada si otro da igual o más de las dos
    { key = "ferocity", items = { 250350 }, coversAll = {
        { 17538, 1250918, 11334 },               -- Agi: Mongoose, Cunning, Greater Agility (+25)
        { 1250986, 11405, 16323, 17537 } } },    -- Str: Grizzly, Greater Strength (+25), Juju Power (+30), Brute Force (+18)
    { key = "grizzly", confirmed = true, items = { 250351 } },     -- Elixir of the Grizzly (Str + crit)
    { key = "owl", confirmed = true, items = { 250337 } },         -- Elixir of the Owl (Int + crit)
    { key = "whale", items = { 250348 } },       -- Elixir of the Whale (Spi + crit)
    { key = "sagesF", items = { 250338 } },      -- Elixir of Sages (Spi + crit)
    { key = "phalanx", items = { 250329 } },     -- Elixir of the Phalanx (salud + armadura)
    { key = "wicked", items = { 250336 } },      -- Elixir of Wicked Regeneration
    { key = "cleric", items = { 250333 } },      -- Greater Cleric's Elixir (sanación)
    { key = "nature", items = { 250343 } },      -- Elixir of Nature Power
    -- Familiares (Intelecto): un familiar a la vez (se asume; sin probar juntos)
    { key = "familiar", confirmed = true, items = { 275069, 277483, 277493 } }, -- Scroll of Rat / Frog / Cat Familiar
    -- Alcohol con estadística (15 min): se acumula con la comida y con todo lo demás (FAQ Icy Veins).
    -- Entre alcoholes de la misma estadística se asume que queda uno (sin probar). Auras: Light 25037 +5,
    -- Dark 25722 +10, Black Label 25804 +15, Gordok 22789 +10 Sta; Kreeg's 22790 +25 Spi (wowhead.com/forever)
    { key = "rumsey", label = L["Alcohol (Stamina)"],
      items = { 20709, 21114, 21151,             -- Rumsey Rum Light, Dark, Black Label
                18269 } },                       -- Gordok Green Grog
    { key = "kreeg", items = { 18284 } },        -- Kreeg's Stout Beatdown (Espíritu)
    -- Dragonbreath Chili: probabilidad de escupir fuego al golpear, 10 min (aura 15852, wowhead.com/forever).
    -- No es Well Fed: se acumula con la comida (comer primero la comida). Opcional, en la grilla de comida
    { key = "chili", optional = true, food = true, auras = { 15852 }, items = { 12217 } },

    ------------------------------------------------------------------ Descubiertos en el juego
    -- (generado por tools/import_discoveries.py: no editar a mano dentro del bloque)
    -- BEGIN DISCOVERED
    { key = "d247755", confirmed = true, items = { 247755 } }, -- Elixir of Minor Force > Elixir of Minor Force (1245249, 30 min)
    { key = "d227286", confirmed = true, items = { 227286 } }, -- Warmed Rumsey Rum with Cream > Warmed Rumsey with Cream (460332, 45 min)
    -- END DISCOVERED
}

-- Piedras, aceites y venenos con su encantamiento de arma ya comprobado.
--   text    = línea del tooltip del arma (cliente en inglés; en otros idiomas se aprende)
--   enchant = ID del encantamiento temporal (vale en cualquier idioma)
-- Lo que no está aquí se aprende al usarlo: "probable" y confirmado tras 3 aplicaciones iguales.
ns.WEAPON_DB = {
    [2862]  = { text = "Sharpened +2", enchant = 40 },            -- Rough Sharpening Stone (probado)
    [2871]  = { text = "Sharpened +4", enchant = 14 },            -- Coarse Sharpening Stone (probado)
    [7964]  = { text = "Sharpened +6", enchant = 483 },           -- Solid Sharpening Stone (probado)
    [7965]  = { text = "Weighted +6" },                           -- Solid Weightstone (probado)
    [12404] = { text = "Sharpened +8" },                          -- Dense Sharpening Stone (probado)
    [12643] = { text = "Weighted +8", enchant = 1703 },           -- Dense Weightstone (probado)
    [18262] = { enchant = 2506 },                                 -- Elemental Sharpening Stone (texto: se aprende)
    -- aceites de encantador (hechizos 25117-25123 > encantamientos 2623-2629, classicdb):
    -- el arma muestra el nombre del aceite (probado con Wizard Oil: "Wizard Oil", 2627)
    [20744] = { text = "Minor Wizard Oil", enchant = 2623 },
    [20745] = { text = "Minor Mana Oil", enchant = 2624 },
    [20747] = { text = "Lesser Mana Oil", enchant = 2625 },
    [20746] = { text = "Lesser Wizard Oil", enchant = 2626 },
    [20750] = { text = "Wizard Oil", enchant = 2627 },             -- (probado)
    [20749] = { text = "Brilliant Wizard Oil", enchant = 2628 },
    [20748] = { text = "Brilliant Mana Oil", enchant = 2629 },
    -- aceites de alquimia (IDs y nombres en wowhead.com/forever, hechizos 3594 y 3595; texto sin probar en el
    -- juego). Van aquí para que Frost Oil no se confunda con la imbuición Frostbrand del chamán
    [3824]  = { text = "Shadow Oil", enchant = 25 },
    [3829]  = { text = "Frost Oil", enchant = 26 },
    -- venenos de pícaro: la línea del arma es el nombre del veneno (Wowhead)
    [3776]  = { text = "Crippling Poison II", enchant = 603 },
    [8926]  = { text = "Instant Poison IV" },
    [8927]  = { text = "Instant Poison V", enchant = 624 },
    [8928]  = { text = "Instant Poison VI", enchant = 625 },
    [8984]  = { text = "Deadly Poison III" },
    [8985]  = { text = "Deadly Poison IV", enchant = 627 },
}
local ENGLISH = GetLocale and (GetLocale() == "enUS" or GetLocale() == "enGB")
ns.WEAPON_REG = {}
for id, w in pairs(ns.WEAPON_DB) do
    ns.WEAPON_REG[id] = { wtext = ENGLISH and w.text or nil, enchant = w.enchant,
                          exact = true, weapon = true, conf = true, reg = true }
end

-- Ítems del registro que entran en la grilla aunque su buff dure menos de 15 min
-- (Juju Might dura 10 min y es de uso normal en raids)
ns.CONS_ANY_DURATION = { [12460] = true }

-- Índices: ítem > grupo, clave > grupo
ns.CONS_BY_ITEM, ns.CONS_BY_KEY = {}, {}
for _, c in ipairs(ns.CONS_DB) do
    ns.CONS_BY_KEY[c.key] = c
    c.coverSet = {}
    for _, sid in ipairs(c.covers or {}) do c.coverSet[sid] = true end
    for _, id in ipairs(c.items) do ns.CONS_BY_ITEM[id] = c end
end

local GetItemSpellFn = (C_Item and C_Item.GetItemSpell) or GetItemSpell
local GetSpellNameFn = (C_Spell and C_Spell.GetSpellName) or function(id) return (GetSpellInfo(id)) end

-- Nombre del grupo: el suyo, o el del ítem (en el idioma del cliente)
function ns.CatLabel(c, itemId)
    if c.label then return c.label end
    return ns.GetItemName(itemId or c.items[1]) or c.key
end

-- IDs de aura del grupo: el hechizo "Usar" de cada ítem (se completa a medida que el juego lo carga)
function ns.CatUseSpells(c)
    if c.useDone then return c.useSet end
    c.useSet = c.useSet or {}
    local done = true
    for _, sid in ipairs(c.auras or {}) do c.useSet[sid] = true end
    for _, id in ipairs(c.items) do
        local _, sid = GetItemSpellFn(id)
        if sid then
            c.useSet[sid] = true
        else
            done = false
            if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
        end
    end
    c.useDone = done
    return c.useSet
end

-- Nombres de los buffs de clase que cubren el grupo (por si hay rangos que no están en la lista)
function ns.CatCoverNames(c)
    if c.coverNames then return c.coverNames end
    local names = {}
    for sid in pairs(c.coverSet) do
        local n = GetSpellNameFn(sid)
        if n then names[n] = true end
    end
    c.coverNames = names
    return names
end

-- /cxp db: revisa el registro contra el juego (nombre, hechizo "Usar", tipo de estadística)
function ns:DebugConsDB()
    self.Print(L["Consumables registry check:"])
    local missing = 0
    for _, c in ipairs(ns.CONS_DB) do
        local line = {}
        for _, id in ipairs(c.items) do
            local name = ns.GetItemName(id)
            local _, sid = GetItemSpellFn(id)
            local sig = ns.ItemStatSig and ns.ItemStatSig(id)
            if not name then
                missing = missing + 1
                line[#line + 1] = "|cffffd100" .. id .. "?|r"
                if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
            elseif not sid then
                line[#line + 1] = "|cffff6060" .. name .. " (" .. id .. ", no use)|r"
            else
                line[#line + 1] = format("%s|cffaaaaaa(%d>%d %s)|r", name, id, sid, tostring(sig))
            end
        end
        print(format("|cffffffff%s|r%s: %s", ns.CatLabel(c), c.confirmed and " |cff40ff40✓|r" or "",
            table.concat(line, ", ")))
        if c.covers then
            local cv = {}
            for _, sid in ipairs(c.covers) do cv[#cv + 1] = (GetSpellNameFn(sid) or "?") .. "(" .. sid .. ")" end
            print("   " .. L["covered by: "] .. table.concat(cv, ", "))
        end
    end
    print(L["Yellow = still loading (run again) · red = item has no Use effect."])
end
