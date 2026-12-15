---
name: cxp-desplegar
description: Copiar la versión de trabajo de CampXP a la carpeta AddOns de WoW Forever para que Felipe la pruebe en el juego. Usar después de commitear un cambio en dev/1.4.0.
---

# Desplegar al juego

1. Las pruebas deben pasar (`/cxp-probar`).
2. Ver qué se copiaría: `python tools/deploy.py --dry-run`
3. Copiar: `python tools/deploy.py`
   (destino por defecto `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\CampXP`;
   otra ruta con `--dest`). Solo copia lo que cambió: archivos del `.toc` y `Media/`.
4. Si falla por permisos en "Program Files", decírselo a Felipe (puede necesitar ejecutar la terminal
   como administrador o dar permiso de escritura a la carpeta del addon).
5. Decirle a Felipe lo que el script indica:
   - "Basta /reload" → `/reload` en el juego.
   - "Reiniciar el juego" → archivo nuevo o `.toc` cambiado: cerrar y abrir WoW.
   Y qué probar concretamente.
