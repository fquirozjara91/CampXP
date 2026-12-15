# CampXP — notas de trabajo

## Antes y después de cada actualización: revisar consumibles y buffs

En cada versión (al empezar los cambios y otra vez antes de publicar):

1. Traer el SavedVariables más reciente del PC:
   `WTF\Account\60953056#3\SavedVariables\CampXP.lua` (pedir `/reload` antes si el juego está abierto).
2. Correr el informe:
   `python3 tools/import_discoveries.py <CampXP.lua>`
3. Revisar cada sección:
   - **Grupos a confirmar**: buff visto en el juego para un ítem del registro → se confirma.
   - **Comidas / consumibles nuevos**: guardados en la ventana de revisión (`/cxp dev`).
     Si un consumible nuevo es otro rango de una línea existente (Mageblood, Troll's Blood,
     familiares…), agregarlo a ese grupo a mano antes de escribir.
   - **Armas**: contraste con `ns.WEAPON_DB` (`verificado`, `completar`, `AGREGAR`, `DIFERENCIA`).
     `completar`/`AGREGAR` se aplican a mano; una `DIFERENCIA` se investiga antes de cambiar nada.
   - **No se acumulan**: pares de buffs que se reemplazaron → agrupar a mano.
4. Aplicar con `--write`, volver a correr el informe (debe quedar en 0) y correr las pruebas.
5. Lo que no se pueda confirmar en el juego se verifica en wowhead.com/forever
   y se marca en el comentario de dónde viene.

## Publicar (solo cuando Felipe lo pide)

1. Subir `## Version` en `CampXP.toc` y agregar la entrada en `CHANGELOG.md`.
2. `python3 tools/gen_changelog.py`
3. Commit, push de `dev/1.4.0` y `git push origin HEAD:main` (la Action "Release to CurseForge" publica).
4. Verificar la ejecución (`gh run list`, log con "Uploading… Success").

El token de CurseForge vive solo como secret `CF_API_KEY` en GitHub: nunca se pide ni se muestra.
