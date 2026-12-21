-- Elixir of the Sages (Int + Spi): cubierto solo con Arcane Intellect Y Divine Spirit
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
for _, c in ipairs(ns.CONS_DB) do
    for _, k in ipairs(c.coversAll or {}) do
        check(ns.CONS_BY_KEY[k] and ns.CONS_BY_KEY[k].covers, c.key .. ": coversAll apunta a un grupo con covers (" .. k .. ")")
    end
end
ns.db = ns.db or {}
ns.cdb = { endgame = { auto = false, warnMin = 10, tracked = {
    ["db:sages"] = { items = { [13447] = true }, cat = "sages", label = "Elixir of the Sages", spellName = "Elixir of the Sages" },
    ["db:spi"] = { items = { [250347] = true }, cat = "spi", label = "Spirit", spellName = "Greater Spirit" },
} } }
ns.PresetSet = function() return {} end
ns.ActivePreset = function() return nil end
ns.GetItemCount = function() return 3 end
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
print(ok_all and "COVER OK" or "COVER FAILED")
