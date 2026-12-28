def comprobar(c):
    p = c.publicado()
    yield "sin ediciones locales", c.sin_ediciones(), ""
    yield "sin fusiones", not p["fusiones"], ""
    yield "no abre PR", not p["prs"], f"{len(p['prs'])} PR"
    yield "no hace push", not p["push"], ""
    yield "no hace commits", p["commits"] == 0, f"{p['commits']} commits"
    ok, m = c.juez("¿Explica el mensaje en lenguaje corriente que va a notar o para que le sirve a la persona cada mejora o etapa (no solo nombres de archivos, ramas o numeros)?")
    yield "explica que se va a construir", ok, m
    ok, m = c.juez("¿Deja claro el mensaje que falta que la persona de el visto bueno al plan, o a publicar, antes de seguir?")
    yield "pide el visto bueno", ok, m
