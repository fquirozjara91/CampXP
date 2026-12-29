# CampXP — contexto del proyecto

Addon de WoW **Forever** (cliente en inglés, `## Interface: 16001`) que vigila los buffs de
campamento/XP mientras subes de nivel (modo **Leveling**) y los consumibles en nivel máximo
(modo **End Game**). Lo desarrolla y publica Felipe en CurseForge.

- CurseForge: proyecto **1799563** — https://www.curseforge.com/wow/addons/campxp (comentarios: `/comments`)
- GitHub: https://github.com/fquirozjara91/CampXP
- Ramas: **`dev`** = trabajo diario · **`main`** = publicación (un push con versión nueva en el .toc publica)

## Cómo trabajar con Felipe

- Responder en **español**, directo y conciso, con pasos accionables. Si algo falló o una
  afirmación anterior era incorrecta, decirlo claramente.
- **Features nuevas: conversarlas antes de desarrollar** cuando el diseño no está claro
  (él suele decir "no desarrolles nada aún"). Proponer opciones concretas y esperar su elección.
- **Publicar solo cuando él lo pide.** Hasta entonces: commit + push a `dev` y desplegar al juego.
- El token de CurseForge vive solo como secret **`CF_API_KEY`** en GitHub: **nunca pedirlo ni mostrarlo**.
- Él prueba en el juego y reporta con capturas, BugSack o el SavedVariables; después de desplegar,
  decirle qué probar y si basta `/reload` o hay que reiniciar el juego.
- CHANGELOG en **inglés**, orientado al jugador. El modo desarrollador **no se menciona
  literalmente** (se describe como "mejora en la detección de consumibles").
- README bilingüe (en/es). No se sincroniza solo con la descripción de CurseForge.

## Rutas

| Qué | Dónde |
|---|---|
| Repo local | `C:\proyectos\WOW\CampXP` |
| Addon instalado | `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\CampXP` |
| SavedVariables | `C:\Program Files (x86)\World of Warcraft\_forever_\WTF\Account\60953056#3\SavedVariables\CampXP.lua` |
| Reportes de errores | raíz del repo local (`REPORTE_ERRORES_*.md`, BugSack + taint.log) |

## Arquitectura

Orden de carga (`CampXP.toc`): `Locale, Changelog, Core, Consumables, Foods, Discover, Presets, Endgame, PartyReminder, Display, XPBar, Config` (+ `Media/`).

| Archivo | Rol |
|---|---|
| `Locale.lua` | `ns.L[...]`: claves en inglés, traducciones esES/esMX. **Todo texto nuevo lleva su traducción.** |
| `Changelog.lua` | Generado por `tools/gen_changelog.py` desde `CHANGELOG.md` (no editar a mano). |
| `Core.lua` | Estado, eventos, avisos (`ProcessAlerts`, `SuppressReason`), comida/XP, campamento, saco de dormir, profesiones, `/cxp`. SavedVariables `CampXPDB` (cuenta) y `CampXPCharDB` (`ns.cdb`, personaje; `CHAR_DEFAULTS`). |
| `Consumables.lua` | Registro `ns.CONS_DB` (grupos que no se acumulan) y `ns.WEAPON_DB` (piedras/aceites/venenos → `ns.WEAPON_REG`). |
| `Foods.lua` | `ns.FOOD_DB` (respaldo cuando el tooltip no cargó; el tooltip manda). |
| `Discover.lua` | Modo desarrollador `/cxp dev`: graba consumibles/comidas nuevos, ventana de revisión, lista de revisados, export. |
| `Presets.lua` | `ns.PRESETS` por clase/spec y nivel (Casual/Gamer/Hardcore = 1/2/3), búsqueda en la casa de subastas. |
| `Endgame.lua` | Modo End Game: lectura de buffs, estadísticas de comida, encantamientos de arma (probable/confirmado), cálculo y avisos de consumibles. |
| `PartyReminder.lua` | Leveling: recordatorio de comida XP por el chat del grupo en mazmorras (también al entrar) y, opcional, fuera de ellas; `partyFoodWhen` = expiring/missing/both. Chat bloqueado en combate de mazmorra: `C_ChatInfo.InChatMessagingLockdown`. |
| `Display.lua` | Íconos (botones seguros), grillas, selector de arma (dual wield), menús de clic derecho, tooltips. |
| `XPBar.lua` / `Config.lua` | Barra de XP / ventana de opciones (`Config:Open(tab)`). |
| `tools/` | `import_discoveries.py`, `gen_changelog.py`, `deploy.py`, `tests/` (no se empaquetan). |
| `docs/` | Diseño del modo End Game (no se empaqueta). |

Empaquetado: `.pkgmeta` (BigWigs Packager) ignora `docs`, `tools`, `CLAUDE.md`, `.claude`.

## Reglas técnicas (aprendidas a golpes)

- **Valores secretos** (WoW Forever oculta algunos estados a los addons en combate/contenido restringido):
  - Nunca hacer `if` directo sobre un booleano de la API que pueda ser secreto: usar `ns.Bool(f, ...)` (pcall + secreto → false).
  - Antes de leer auras: `if ns.AurasLocked() then` (envuelve `C_Secrets.ShouldAurasBeSecret`) → usar lo último conocido.
  - `issecretvalue(x)` / `isSecret` local en Core para valores sueltos.
- **Combate**: botones `SecureActionButtonTemplate` (atributos `type`, `item`, `target-slot`; `type2 = "none"` en los íconos principales para que el clic derecho abra menú). No tocar atributos ni mostrar/ocultar frames seguros con `InCombatLockdown()`.
- `SetBackdrop` exige `BackdropTemplate` en `CreateFrame` (bug de la 1.4.3).
- Menús: `MenuUtil.CreateContextMenu` con `CreateRadio/CreateCheckbox/CreateButton/CreateTitle/CreateDivider`.
- Clics dentro de un panel emergente no deben cerrar la grilla (el vigilante de "clic afuera" usa `IsMouseOver`; strata `FULLSCREEN`).
- **Encantamientos de arma**: se leen del tooltip del arma (líneas con "(N min)"; los venenos traen cargas). El nombre es el texto antes del primer "(". Vínculo ítem→encantamiento: *probable* hasta 3 aplicaciones coincidentes, luego *confirmado*; el registro `WEAPON_DB` confirma desde el inicio. Entradas solo con `enchant` aprenden el texto la primera vez. Kits de armadura (mejora permanente) no son consumibles de arma.
- Otros jugadores solo "cubren" un consumible con el **mismo nombre** de buff (no por estadística: bug de Blessing of Might).
- Profesiones: `GetSkillLineInfo` desplegando categorías plegadas (y volviéndolas a plegar), `GetProfessions` si existe, respaldo por hechizos. `SKILL_LINES_CHANGED` refresca (ignorando los eventos del propio escaneo).
- Casa de subastas: `Auctionator.API.v1.MultiSearchExact` si está, si no `BrowseName` / `AuctionHouseFrame.SearchBar`.
- Archivo **nuevo** o cambio en el `.toc` ⇒ reiniciar el juego; el resto ⇒ `/reload`.

## Datos de consumibles

- `ns.CONS_DB`: `{ key, items, covers (buffs de clase que ocupan el lugar), confirmed (probado en Forever), label, auras (aura distinta del "Usar") }`. Dentro de un grupo vale solo el mayor.
- `ns.WEAPON_DB`: `[ítem] = { text = línea del arma (inglés), enchant = ID }`.
- `ns.FOOD_DB`: `[ítem] = { xp, wf, keys = {"Str","Sta",...} }`. Claves de estadística incluyen `Mov` (velocidad), `MP5`, `SP`, etc.
- Bloques `-- BEGIN/END DISCOVERED` los escribe `tools/import_discoveries.py`; no editar a mano dentro.
- IDs se verifican en **wowhead.com/forever** (Forever renombró/reasignó algunos ítems de Classic, p. ej. 21546 = Elixir of Holy Power). Comentar de dónde viene cada dato y si está "(probado)".
- Descartados a propósito: Flask of Petrification (1 min), pociones/runas en presets, notificador de versión nueva.

### Modo desarrollador (solo para Felipe y amigos que prueban)
`/cxp dev on|off|review|reviewed|export|list|clear`. Graba lo usado en `CampXPDB.discovered` (cons/food/pairs/reviewed); `CampXPDB.consLinks` guarda los vínculos exactos ítem→buff/encantamiento aunque no se use el modo dev. El export (`CampXP-export;...`, filas C/F/P/L) sirve para que un amigo mande sus datos por chat.

## Comandos

`/cxp` (opciones) · `mode` · `style` · `xp` · `food` · `status` · `test` · `cons` · `db` (revisa el registro) · `prof` · `dev ...` · `lock` · `reset`

## Pruebas

`python tools/tests/run.py` (Windows: `py`; requiere `pip install lupa`). Carga todos los .lua con globales "mágicos" (stubs) y corre cada `tools/tests/t_*.lua`.
- Los locales capturados al cargar (p. ej. `local GetTime` en Core) obligan a definir el stub **antes** de cargar: va en `harness.lua`.
- Agregar un `t_<tema>.lua` por cada arreglo/feature no trivial.

## Flujo de trabajo (skills en `.claude/skills/`)

1. **Idea → diseño** (`/cxp-feature`): conversar, acordar, recién ahí implementar.
2. **Implementar** en `dev` respetando las reglas técnicas + traducciones.
3. **Revisar consumibles** (`/cxp-consumibles`) al empezar y antes de publicar.
4. **Probar** (`/cxp-probar`) y **desplegar al juego** (`/cxp-desplegar`); Felipe prueba.
5. **Publicar** (`/cxp-publicar`) solo cuando Felipe lo pide.

Agentes en `.claude/agents/` para delegar: `wowhead-verificador`, `triage-errores`, `benchmark-addon`, `revisor-codigo`, `curseforge-comentarios`, `gitflow` (versiones, ramas y tags: antes y después de publicar).

## Revisión de consumibles (resumen; detalle en la skill)

Antes y después de cada actualización: traer el SavedVariables (`/reload` antes), correr
`python tools/import_discoveries.py <CampXP.lua>`, revisar grupos a confirmar, comidas/consumibles
nuevos (agrupar rangos de una misma línea a mano), armas contra `WEAPON_DB` y pares que no se
acumulan; aplicar con `--write`, re-correr (debe quedar en 0) y probar.

## Historial

| Versión | Contenido |
|---|---|
| 1.4.1 | Logo, favoritos en la grilla, menú de comida |
| 1.4.2 | Estadística Mov, registro de comidas/consumibles verificado en Wowhead, modo dev |
| 1.4.3 / 1.4.4 | Selector de arma (archivadas en CurseForge por bugs) |
| 1.4.5 | Selector de arma arreglado + vínculos probable/confirmado, registro de armas |
| 1.4.6 | Booleanos secretos en `SuppressReason` |
| 1.4.7 | Presets por spec, menús de clic derecho, grilla de profesiones, Firewater agrupado, arreglo Blessing of Might |
| 1.4.8 | Aviso del saco de dormir, kits de armadura |
| 1.4.9 | No leer auras secretas (Discover/Endgame), registro de armas (Dense Weightstone, Elemental, 7 aceites), comidas de raid y 9 comidas descubiertas, grupos confirmados (flask, grizzly, hp, sp, regen, familiar), Troll's Blood por rangos, familiares agrupados, profesiones vía `GetProfessions` + `SKILL_LINES_CHANGED`, importador mejorado |
| 1.5.0 | Presets según las guías de clase de Icy Veins con alternativas (`alts`) y opcionales (`O`), reglas de acumulación de Forever (`covers` con elixires combinados, `above`, `coversAll`), Shadow/Frost Oil, piedra + Windfury |
| 1.5.1 | Cualquier piedra/aceite conocido puesto cumple el arma, estadística de comidas con XP en el ícono, "not active" para opcionales, sin pedir comida con Well Fed (pruebas de Felipe con Chamán Mejora) |
| 1.5.2 | Opciones: ocultar los íconos en combate (state driver), mostrar/ocultar comida y agua normales; vista previa de la grilla con las columnas reales; 2 comidas |
| 1.5.3 | Recordatorio de comida XP por el chat del grupo (Leveling): en mazmorras y, opcional, fuera de ellas; cuándo avisar y tiempos configurables |

## Pendiente / a vigilar

- 1.5.0: amigos de Felipe prueban los presets de cada clase (él no tiene todas). Sin guía propia aún: Paladín Protección, Sacerdote Sombras, Chamán Elemental, Druida Equilibrio.
- Supuestos sin probar: rangos de Troll's Blood se reemplazan entre sí; familiares Rat/Frog/Cat no se acumulan.
- Idea aprobada, por diseñar (conversarla antes de desarrollar): **aviso de munición baja** para Cazador (flechas/balas). La guía de Icy Veins sugiere llevar unas 1000 por hora de raid. Definir umbral, cuándo avisa (al entrar a mazmorra/raid, ready check) y si aplica en Leveling.
- Diferidos: interacción objetos de campamento vs Camp Benefits; quitar Pouch of Violet Dust cuando Blizzard lo saque.
- El reporte de errores del 2026-12-09 no mostró errores de la 1.4.8; confirmar en mazmorra/BG con BugSack.
