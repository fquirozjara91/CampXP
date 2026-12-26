-- Opción "ocultar los íconos en combate": state driver, y nunca se toca con el bloqueo de combate
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
local D, log, combat = ns.Display, {}, false
InCombatLockdown = function() return combat end
RegisterStateDriver = function(f, k, v) log[#log + 1] = "reg:" .. k .. ":" .. v end
UnregisterStateDriver = function(f, k) log[#log + 1] = "unreg:" .. k end
local stops = 0
D.anchor = { Show = function() log[#log + 1] = "show" end, StopMovingOrSizing = function() stops = stops + 1 end,
             GetPoint = function() return "CENTER", nil, "CENTER", 0, 0 end }
D.buttons = {}
D.PlaceIcons = function() end
local CATS = ns.CATEGORIES
ns.CATEGORIES = {}
ns.cdb = { enabled = {}, pos = {} }
D:UpdateSecure()
check(#log == 0, "apagada por defecto: no toca nada")
ns.cdb.hideInCombat = true
combat = true
D:UpdateSecure()
check(#log == 0 and D.secureDirty, "activada en combate: espera a que termine")
combat = false
D:UpdateSecure()
check(log[1] == "reg:visibility:[combat] hide; show", "al salir de combate se registra")
D:UpdateSecure()
check(#log == 1, "no se registra dos veces")
ns.cdb.hideInCombat = false
D:UpdateSecure()
check(log[2] == "unreg:visibility" and log[3] == "show", "desactivada: vuelve a mostrarlos")
D:StopDrag()
check(stops == 0, "sin arrastre no mueve nada")
D.anchor.dragging = true
D:StopDrag() D:StopDrag()
check(stops == 1, "arrastre a medias: se suelta una vez")
ns.CATEGORIES = CATS
print(ok_all and "COMBATHIDE OK" or "COMBATHIDE FAILED")
