---
name: cxp-feature
description: Flujo completo de CampXP para una feature, mejora o arreglo, desde la idea o el reporte (captura, BugSack, comentario, otro addon) hasta dejarla desplegada en el juego para que Felipe la pruebe. Usar cuando Felipe propone algo nuevo, reporta un bug o pide analizar otro addon.
---

# Feature / arreglo de CampXP: de la idea al juego

Rama de trabajo: `dev/1.4.0`. Nada se publica en CurseForge en esta skill (eso es `/cxp-publicar`).

## 1. Entender y acotar
- Reporte de bug con captura/BugSack/`REPORTE_ERRORES_*.md` → delegar el análisis al agente
  **`triage-errores`** (archivo:línea, causa, arreglo propuesto) mientras lees el código implicado.
- Idea inspirada en otro addon → agente **`benchmark-addon`** con la ruta de ese addon.
- Comentarios de jugadores → agente **`curseforge-comentarios`**.
- Si el diseño no es obvio: **no desarrollar todavía**. Proponer 2-3 opciones concretas
  (qué se ve, dónde, qué se guarda) y esperar la elección de Felipe. Si él ya dio el diseño, seguir.

## 2. Revisar datos frescos
Correr `/cxp-consumibles` si el cambio toca consumibles, comidas o armas (y siempre al empezar una versión).

## 3. Implementar
- Respetar las reglas técnicas de `CLAUDE.md` (valores secretos con `ns.Bool`/`ns.AurasLocked`,
  nada de atributos seguros en combate, `BackdropTemplate`, etc.).
- Todo texto visible: clave en inglés en `ns.L[...]` + traducción esES/esMX en `Locale.lua`.
- Datos nuevos (IDs de ítems/buffs/encantamientos): verificarlos con el agente
  **`wowhead-verificador`** (en paralelo si son varios) y comentar la fuente en el código.
- Opciones nuevas por personaje → `CHAR_DEFAULTS` en `Core.lua`.

## 4. Probar
`/cxp-probar`: agregar un `tools/tests/t_<tema>.lua` que cubra el cambio y correr toda la suite.
En cambios grandes o antes de publicar, pedir al agente **`revisor-codigo`** una revisión del diff
(no la hace quien escribió el código).

## 5. Guardar y desplegar
- Commit descriptivo en inglés y `git push origin dev/1.4.0`.
- `/cxp-desplegar` al juego.
- Responder a Felipe (en español, breve): qué cambió, qué probar en el juego, si basta `/reload`
  o hay que reiniciar, y que queda sin publicar.
