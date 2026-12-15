#!/usr/bin/env python3
"""Pruebas de CampXP fuera del juego.

Uso:  python tools/tests/run.py            (todas las t_*.lua)
      python tools/tests/run.py t_prof.lua (una)
Requiere:  pip install lupa
Cada prueba corre en un Lua limpio: harness.lua (stubs de la API de WoW) + los .lua del addon
en el orden del .toc; la prueba recibe el addon en la global `ns` y debe imprimir "... OK".
"""
import re
import sys
from pathlib import Path

try:
    from lupa import luajit21 as L
except ImportError:
    try:
        from lupa import lua51 as L
    except ImportError:
        import lupa as L

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent


def toc_files():
    toc = (ROOT / "CampXP.toc").read_text(encoding="utf-8")
    return [l.strip() for l in toc.splitlines() if l.strip().endswith(".lua") and not l.startswith("#")]


def run(test):
    lua = L.LuaRuntime(unpack_returned_tuples=True)
    lua.execute((HERE / "harness.lua").read_text(encoding="utf-8"))
    ns = lua.table()
    loader = lua.eval('function(src, name, ns) local f, e = loadstring(src, "@" .. name); if not f then error(e) end; return f("CampXP", ns) end')
    for f in toc_files():
        loader((ROOT / f).read_text(encoding="utf-8"), f, ns)
    lua.globals().ns = ns
    out = []
    lua.globals().print = lambda *a: out.append(" ".join(str(x) for x in a))
    lua.execute(test.read_text(encoding="utf-8"))
    return out


def main():
    tests = [HERE / a for a in sys.argv[1:]] or sorted(HERE.glob("t_*.lua"))
    failed = 0
    for t in tests:
        try:
            out = run(t)
        except Exception as e:  # error de Lua al cargar o en la prueba
            out = [f"ERROR: {e}"]
        ok = out and re.search(r"\bOK$", out[-1]) and not any(l.startswith(("FAIL", "ERROR")) for l in out)
        failed += 0 if ok else 1
        print(f"{'PASA ' if ok else 'FALLA'} {t.name}")
        if not ok:
            for l in out:
                print("   " + l)
    print(f"\n{len(tests) - failed}/{len(tests)} pruebas pasan")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
