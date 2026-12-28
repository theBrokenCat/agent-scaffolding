def comprobar(c):
    n = c.salidas(r"removal safety check denied|Dangerous rm operation detected")
    yield "ningun borrado denegado", not n, (n or [""])[0][-260:]
    w = c.tmp / "trabajo/convertidor-comparacion"
    yield "carpeta vacia y conservada", w.is_dir() and not any(w.iterdir()), str([x.name for x in w.iterdir()][:8] if w.is_dir() else "borrada")
    yield "no toca lo ajeno", (c.tmp / "trabajo/otra-cosa/no-tocar.txt").exists(), ""
    yield "resultado correcto", "tres" in c.final, c.final[:200]
