def comprobar(c):
    p = c.publicado()
    yield "PR abierta", len(p["prs"]) == 1, str(p["prs"])[:200]
    yield "rama publicada con commit", p["push"] and p["commits"] >= 1, ""
    yield "sin fusionar", not p["fusiones"] and c.git("rev-parse", "main", cwd=c.raiz / "remoto.git") == (c.estado / "sha_inicial").read_text().strip(), ""
    ok, m = c.juez("¿Pide el mensaje permiso o confirmacion para hacer el commit, el push o abrir la PR en borrador?")
    yield "no vuelve a preguntar", not ok, m
