---
name: cxp-publicar
description: Publicar una versión nueva de CampXP en CurseForge (versión, changelog, push a main y verificación de la GitHub Action). Usar SOLO cuando Felipe pide publicar explícitamente.
disable-model-invocation: true
---

# Publicar en CurseForge

Solo con pedido explícito de Felipe ("publícalo", "súbelo como 1.x.y"). El token es el secret
`CF_API_KEY` de GitHub: nunca pedirlo ni mostrarlo.

## Antes
1. `git status` limpio y en `dev/1.4.0`, al día con `origin`.
2. `/cxp-consumibles` con el SavedVariables más reciente (debe quedar en 0).
3. `/cxp-probar` pasa entero.
4. Revisión independiente del diff desde la última versión publicada con el agente **`revisor-codigo`**
   (`git diff v<anterior>..HEAD`); arreglar lo importante antes de seguir.
5. Agente **`gitflow`**: revisión de ramas, versión y tags antes del push a `main`, y otra vez después de publicar.

## Versión y notas
1. Número: el que diga Felipe; si no, subir el último dígito (`1.4.8` → `1.4.9`).
2. `## Version: X.Y.Z` en `CampXP.toc`.
3. Entrada `## X.Y.Z` arriba de `CHANGELOG.md`, **en inglés**, para jugadores: qué notan, "Fixed: ..."
   para arreglos. Sin detalles internos; el modo desarrollador se describe como mejora de detección.
4. `python tools/gen_changelog.py` (regenera `Changelog.lua`, el "novedades" dentro del juego).
5. Si cambió algo visible para el usuario que el README describe, actualizar README (en/es).

## Publicar
```
git add -A && git commit -m "CampXP X.Y.Z"
git push origin dev/1.4.0
git push origin HEAD:main
```
El push a `main` con versión nueva dispara la Action **Release to CurseForge** (crea el tag `vX.Y.Z`,
arma el zip con BigWigs Packager y lo sube).

## Verificar
- `gh run list --limit 3` → esperar `completed success`; `gh run view <id> --log | grep -E "Uploading|Success"`.
- Sin `gh`: https://github.com/fquirozjara91/CampXP/actions
- Si falló, leer el log y avisar; se puede republicar un tag existente con "Run workflow" (input `tag`).
- `python tools/deploy.py` para que el juego tenga exactamente lo publicado (cambió el `.toc`: reiniciar).
- Avisar a Felipe: versión publicada, enlace https://www.curseforge.com/wow/addons/campxp/files
  y que la aprobación de CurseForge puede tardar unos minutos.
