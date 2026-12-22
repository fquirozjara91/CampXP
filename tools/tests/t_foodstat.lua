-- Estadística del Well Fed cuando el tooltip trae la XP en la misma línea (captura de Felipe, 1.5.0)
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local n = 0
local function stat(...)
    local lines = { "Well Fed", ... }
    ns.GetAuraTooltipLines = function() return lines end
    n = n + 1
    return ns:AuraStatText({ auraInstanceID = n, expirationTime = 1000 + n })
end
check(stat("Your Spell Damage is increased by 28. Experience gained from kills increased by 5%.") == "+28 SP", "daño de hechizos + XP en una línea")
check(stat("Your Strength is increased by 20. Additionally, experience gained from kills is increased by 5%.", "29 minutes remaining") == "+20 Str", "Fuerza + XP + tiempo")
check(stat("Your Stamina is increased by 15.\nExperience gained from kills increased by 5%.") == "+15 Sta", "XP en otro renglón de la misma línea")
check(stat("Your Stamina is increased by 15.", "Experience gained from kills increased by 5%.") == "+15 Sta", "XP en línea aparte (como antes)")
check(stat("Stamina and Spirit increased by 12.") == "+12 Sta/Spi", "sin XP (como antes)")
check(stat("Experience gained from kills increased by 5%.") == nil, "solo XP: sin estadística")
-- tooltip incompleto primero, completo después: no debe quedar guardado "sin estadística"
local a = { auraInstanceID = 900, expirationTime = 5000 }
ns.GetAuraTooltipLines = function() return { "Well Fed", "29 minutes remaining" } end
check(ns:AuraStatText(a) == nil, "tooltip incompleto: sin estadística todavía")
ns.GetAuraTooltipLines = function() return { "Well Fed", "Your Strength is increased by 20.", "29 minutes remaining" } end
check(ns:AuraStatText(a) == "+20 Str", "tooltip completo: aparece")
print(ok_all and "FOODSTAT OK" or "FOODSTAT FAILED")
