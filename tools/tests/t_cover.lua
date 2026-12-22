-- Elixir of the Sages (Int + Spi): cubierto solo con Arcane Intellect Y Divine Spirit
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
for _, c in ipairs(ns.CONS_DB) do
    for _, k in ipairs(c.coversAll or {}) do
        if type(k) == "string" then check(ns.CONS_BY_KEY[k] and ns.CONS_BY_KEY[k].covers, c.key .. ": coversAll apunta a un grupo con covers (" .. k .. ")") end
    end
end
ns.db = ns.db or {}
ns.cdb = { endgame = { auto = false, warnMin = 10, tracked = {
    ["db:sages"] = { items = { [13447] = true }, cat = "sages", label = "Elixir of the Sages", spellName = "Elixir of the Sages" },
    ["db:spi"] = { items = { [250347] = true }, cat = "spi", label = "Spirit", spellName = "Greater Spirit" },
} } }
ns.PresetSet = function() return {} end
ns.PresetAlts = function() return {} end
ns.ActivePreset = function() return nil end
ns.GetItemCount = function(id) return id == 12451 and 0 or 3 end
ns.ItemStatSig = function() return nil end
ns.IsPermanentEnhancement = function() return false end
ns.IsFavorite = function() return false end
ns.LinkedBuffName = function() return nil end
ns.ItemLink = function() return nil end
local AI = { name = "Arcane Intellect", expirationTime = NOW + 1700 }
local DS = { name = "Divine Spirit", expirationTime = NOW + 1200 }
local function run(auras)
    ns.auras = auras
    local s, by = {}, {}
    ns:ComputeConsumables(s, NOW)
    for _, r in ipairs(s.list) do by[r.key] = r end
    return by["db:sages"], by["db:spi"]
end
local sa, sp = run({})
check(not sa.active and not sp.active, "sin buffs: faltan los dos")
sa = run({ [10157] = AI })
check(not sa.active, "solo Arcane Intellect: Sages aún sirve")
sa, sp = run({ [27841] = DS })
check(not sa.active and sp.coveredBy == "Divine Spirit", "solo Divine Spirit: cubre Greater Spirit, no Sages")
sa = run({ [10157] = AI, [27841] = DS })
check(sa.active and sa.coveredBy == "Divine Spirit" and sa.remaining == 1200, "los dos: Sages cubierto, hasta que venza el primero")
-- elixires combinados que anulan a los simples (guía de tanque: Phalanx reemplaza salud y armadura)
local function covered(key, item, spell, name)
    ns.cdb.endgame.tracked = { ["db:" .. key] = { items = { [item] = true }, cat = key, label = key, spellName = "x" } }
    ns.auras = { [spell] = { name = name, own = true, expirationTime = NOW + 3000 } }
    local s = {}
    ns:ComputeConsumables(s, NOW)
    return s.list[1].coveredBy == name
end
check(covered("hp", 250335, 1250920, "Elixir of the Phalanx"), "Phalanx cubre Greater Fortitude")
check(covered("prot", 13445, 1250920, "Elixir of the Phalanx"), "Phalanx cubre Greater Defense")
check(covered("agi", 10309, 17538, "Elixir of the Mongoose"), "Mongoose cubre el pergamino de Agilidad")
check(covered("int", 9179, 1250940, "Elixir of the Owl"), "Owl cubre Greater Intellect")
check(covered("spi", 250347, 1250981, "Elixir of the Whale"), "Whale cubre Greater Spirit")
check(covered("sta", 10307, 17537, "Elixir of Brute Force"), "Brute Force cubre el pergamino de Aguante")
check(covered("str", 10310, 1250986, "Elixir of the Grizzly"), "Grizzly cubre el pergamino de Fuerza")
ns.GetItemCount = function(id) return id == 12451 and 1 or 0 end
check(not covered("str", 12451, 1250986, "Elixir of the Grizzly"), "Grizzly no cubre Juju Power (+30)")
check(not covered("str", 10310, 17538, "Elixir of the Mongoose"), "Mongoose no cubre Fuerza")
-- Ferocity (Str + Agi): solo cubierto si las dos estadísticas vienen de otro lado
local function ferocity(auras)
    ns.cdb.endgame.tracked = { ["db:ferocity"] = { items = { [250350] = true }, cat = "ferocity", label = "f", spellName = "x" } }
    ns.auras = auras
    local s = {}
    ns:ComputeConsumables(s, NOW)
    return s.list[1].coveredBy
end
local MON = { name = "Elixir of the Mongoose", own = true, expirationTime = NOW + 900 }
local STR = { name = "Greater Strength", own = true, expirationTime = NOW + 2000 }
check(not ferocity({ [17538] = MON }), "Mongoose solo: Ferocity aún da Fuerza")
check(ferocity({ [17538] = MON, [11405] = STR }) == "Elixir of the Mongoose", "Mongoose + Greater Strength: Ferocity no suma")
print(ok_all and "COVER OK" or "COVER FAILED")
