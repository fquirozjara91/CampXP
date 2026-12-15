local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
-- ventana de habilidades: categoría "Professions" plegada con Mining dentro
local lines = { { "Professions", true, false } }
local hidden = { { "Mining", false } }
GetNumSkillLines = function() return #lines end
GetSkillLineInfo = function(i) local l = lines[i]; if l then return l[1], l[2], l[3] end end
local fired = 0
ExpandSkillHeader = function(i) lines[i][3] = true; for _, h in ipairs(hidden) do table.insert(lines, i + 1, h) end; fired = fired + 1 end
CollapseSkillHeader = function(i) lines[i][3] = false; for _ = 1, #hidden do table.remove(lines, i + 1) end; fired = fired + 1 end
IsPlayerSpell = function() return false end
-- API moderna: Pesca (356) y Cocina por nombre
GetProfessions = function() return nil, nil, nil, 7, 8, nil end
GetProfessionInfo = function(i) if i == 7 then return "Angeln", nil, 1, 1, 0, 0, 356 elseif i == 8 then return "Cooking", nil, 1, 1, 0, 0, 999 end end

local have = ns:PlayerProfessions()
check(have[10] and have[7] and have[3], "Minería (ventana) + Pesca (ID) + Cocina (nombre)")
check(not have[1], "sin Alquimia")
check(#lines == 1 and lines[1][3] == false, "categoría vuelve a plegarse")

-- SKILL_LINES_CHANGED: se ignora justo después del escaneo propio
TIMERS = {}
ns:SKILL_LINES_CHANGED()
check(#TIMERS == 0, "evento propio ignorado")
NOW = NOW + 5
local computed = 0
ns.ComputeState = function() computed = computed + 1 end
ns.Display = { UpdateSecure = function() end, picker = { IsShown = function() return true end }, BuildPicker = function() computed = computed + 10 end }
ns:SKILL_LINES_CHANGED(); ns:SKILL_LINES_CHANGED(); ns:SKILL_LINES_CHANGED()
check(#TIMERS == 1, "eventos seguidos agrupados")
TIMERS[1]()
check(computed == 11, "refresca estado y grilla")
-- el refresco re-escanea y despliega categorías: ese evento no debe volver a disparar otro refresco
TIMERS = {}
ns:PlayerProfessions()
ns:SKILL_LINES_CHANGED()
check(#TIMERS == 0, "sin bucle tras re-escaneo")
print(ok_all and "PROF OK" or "PROF FAILED")
