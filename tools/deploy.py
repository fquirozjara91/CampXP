#!/usr/bin/env python3
"""Copia el addon del repo a la carpeta AddOns del juego (solo lo que cambió).

Uso:  python tools/deploy.py [--dest <carpeta AddOns\\CampXP>] [--dry-run]
Copia los archivos del .toc (y Bindings.xml si existe) y Media/. Al final dice si basta /reload
o hay que reiniciar el juego (archivo nuevo o .toc cambiado).
"""
import filecmp
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEST = Path(r"C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\CampXP")


def files():
    toc = (ROOT / "CampXP.toc").read_text(encoding="utf-8")
    out = ["CampXP.toc", "Bindings.xml"]
    out += [l.strip() for l in toc.splitlines() if l.strip() and not l.startswith("#")]
    out += [str(p.relative_to(ROOT)) for p in (ROOT / "Media").rglob("*") if p.is_file()]
    return [f for f in dict.fromkeys(out) if (ROOT / f).is_file()]


def main():
    args = sys.argv[1:]
    dest = Path(args[args.index("--dest") + 1]) if "--dest" in args else DEST
    dry = "--dry-run" in args
    if not dest.parent.is_dir():
        sys.exit(f"No existe {dest.parent}: ¿ruta del juego distinta? usa --dest")
    changed, new = [], []
    for f in files():
        src, dst = ROOT / f, dest / f
        if dst.exists() and filecmp.cmp(src, dst, shallow=False):
            continue
        (new if not dst.exists() else changed).append(f)
        if not dry:
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
    verb = "Se copiarían" if dry else "Copiados"
    print(f"{verb}: {len(changed) + len(new)}  ({', '.join(changed + new) or 'nada'})")
    if new or "CampXP.toc" in changed:
        print("→ Reiniciar el juego (archivo nuevo o .toc cambiado).")
    elif changed:
        print("→ Basta /reload.")


if __name__ == "__main__":
    main()
