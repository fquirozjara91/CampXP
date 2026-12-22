-- Entorno mínimo: globales desconocidos = stubs "mágicos"
local function magic(name)
  local t = {}
  return setmetatable(t, { __index = function(_, k) return magic(name .. "." .. tostring(k)) end,
                           __call = function() return nil end })
end
setmetatable(_G, { __index = function(_, k) return magic(k) end })
-- hechizo "Usar" de los ítems: cada prueba llena ITEM_SPELLS[id] = spellId
ITEM_SPELLS = {}
C_Item = setmetatable({ GetItemSpell = function(id) if ITEM_SPELLS[id] then return "use" .. id, ITEM_SPELLS[id] end end },
                      getmetatable(magic("C_Item")))
issecretvalue = function() return false end
NOW = 1000
GetTime = function() return NOW end
ITEM_SPELL_TRIGGER_ONUSE = "Use:"
GetLocale = function() return "enUS" end
TIMERS = {}
C_Timer = { After = function(t, f) TIMERS[#TIMERS + 1] = f end, NewTicker = function() return {} end }
C_EventUtils = nil
InCombatLockdown = function() return false end
format = string.format; strsplit = function() end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
tinsert = table.insert
UnitClass = function() return "Shaman", "SHAMAN" end
local function frame()
  local f = {}
  return setmetatable(f, { __index = function(_, k)
    return function(...) if k == "CreateFontString" or k == "CreateTexture" or k == "CreateAnimationGroup" then return frame() end end
  end })
end
CreateFrame = function() return frame() end
UIParent = frame()
EVENTS = {}
