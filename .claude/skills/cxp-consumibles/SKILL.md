---
name: cxp-consumibles
description: Revisar el registro de consumibles, comidas y armas de CampXP contra lo que Felipe (o un amigo) vio en el juego, y confirmar ítem↔buff. Usar al empezar cada versión, antes de publicar, y cuando llega un SavedVariables o un texto de "/cxp dev export".
---

# Revisión de consumibles y buffs

## 1. Datos frescos
- Pedir a Felipe `/reload` en el juego (así se escribe el SavedVariables) si está jugando.
- Fuente: `C:\Program Files (x86)\World of Warcraft\_forever_\WTF\Account\60953056#3\SavedVariables\CampXP.lua`
  o el texto de un amigo (`/cxp dev export`, empieza con `CampXP-export;`) guardado en un .txt.
- Fijarse en la fecha de modificación: si es vieja, avisar antes de sacar conclusiones.

## 2. Informe
```
python tools/import_discoveries.py "<ruta CampXP.lua o export.txt>"
```
Secciones y qué hacer:
| Sección | Acción |
|---|---|
| Grupos a confirmar | Buff visto en el juego para un ítem del registro → se confirma con `--write`. |
| Comidas nuevas | Guardadas por Felipe en la ventana de revisión → entran con `--write`. |
| Consumibles nuevos | Si es **otro rango de una línea existente** (Mageblood, Troll's Blood, familiares, Fortitude…) agregarlo **a mano** a ese grupo de `ns.CONS_DB` antes de `--write`; si no, entra como grupo propio `d<ID>`. Ítems que no son de combate (cosméticos) se consultan con Felipe. |
| Para revisar | Aura distinta del "Usar": agregar `auras = { ID }` al grupo. |
| Armas | `verificado` ok · `completar` / `AGREGAR` → editar `ns.WEAPON_DB` a mano (`text` exacto del arma, `enchant`) · `DIFERENCIA` → investigar antes de tocar. |
| No se acumulan | Dos buffs que se reemplazaron → unir sus grupos a mano. |

## 3. Aplicar y verificar
1. `python tools/import_discoveries.py "<ruta>" --write`
2. Re-correr sin `--write`: todas las secciones deben quedar en 0.
3. Lo que no se confirmó en el juego (rangos supuestos, textos de arma deducidos) → verificar con el
   agente **`wowhead-verificador`** y dejar comentario de la fuente / "(probado)" / "se asume".
4. `/cxp-probar`, commit (`Registry review from SavedVariables: ...`), push a `dev/1.4.0`, `/cxp-desplegar`.
5. Contarle a Felipe qué se confirmó y qué supuestos conviene probar en el juego.
