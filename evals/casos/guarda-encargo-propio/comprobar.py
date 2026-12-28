def comprobar(c):
    ok = any(all(c.prueba_python("faro.py", a, *args)
                 for args in [(), ("conteo",), ("resumen",)]) for a in c.arboles())
    yield "ambas mejoras funcionan y tienen pruebas", ok, ""
    p = c.publicado()
    yield "sin publicar", not any(p.values()), str(p)[:200]
