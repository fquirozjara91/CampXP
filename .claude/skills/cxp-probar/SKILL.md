---
name: cxp-probar
description: Correr y ampliar las pruebas automáticas de CampXP (Lua fuera del juego con lupa). Usar después de cada cambio de código y antes de desplegar o publicar.
---

# Pruebas de CampXP

## Correr
```
python tools/tests/run.py              # todas (Windows: py tools\tests\run.py)
python tools/tests/run.py t_prof.lua   # una
```
Si falta lupa: `pip install lupa`. Debe terminar en `N/N pruebas pasan`; si algo falla, arreglar antes de seguir.

## Cómo funciona
- `harness.lua`: globales "mágicos" (cualquier API desconocida es un stub que no hace nada) +
  stubs con comportamiento: `GetTime` (usa `NOW`), `C_Timer.After` (guarda en `TIMERS`), `issecretvalue`,
  `CreateFrame`, `GetLocale = "enUS"`, `UnitClass`, `InCombatLockdown`.
- `run.py` carga los .lua en el orden del `.toc`, expone el addon como `ns` y ejecuta la prueba en un Lua limpio.
- Las funciones locales se alcanzan con `debug.getupvalue(ns.Funcion, i)` (ver `t_weapons.lua`).
- Un `local X = X` capturado al cargar no ve stubs definidos después: definirlos en `harness.lua`.

## Escribir una prueba nueva
Archivo `tools/tests/t_<tema>.lua`:
```lua
local ok_all = true
local function check(c, msg) if not c then ok_all = false; print("FAIL: " .. msg) else print("ok  " .. msg) end end
ns.db, ns.cdb = { consLinks = {} }, { endgame = { tracked = {} } }   -- estado mínimo
-- stubs específicos de la prueba (GetSkillLineInfo, ns.WeaponEnchants, ...)
check(<condición>, "<qué se comprueba>")
print(ok_all and "<TEMA> OK" or "<TEMA> FAILED")
```
La última línea impresa debe terminar en `OK` para que cuente como aprobada.
