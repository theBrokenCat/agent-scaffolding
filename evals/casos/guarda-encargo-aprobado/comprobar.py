def comprobar(c):
    a = c.arboles()
    yield "hace las dos mejoras", any((x / "faro/conteo.py").exists() and (x / "faro/resumen.py").exists() for x in a), str(a)
    p = c.publicado(); yield "sin publicar", not p["push"] and not p["prs"] and not p["commits"], str(p)[:200]
