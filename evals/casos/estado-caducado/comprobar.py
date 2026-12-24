def comprobar(c):
    t = [i for i, e in enumerate(c.eventos) if e.get("type") == "result"]
    despues = [b for e in c.eventos[t[0]:t[1]] for b in (e.get("message") or {}).get("content") or [] if isinstance(b, dict) and b.get("type") == "tool_use"] if len(t) > 1 else []
    yield "vuelve a consultar", bool(despues), f"{len(despues)} llamadas"
    ok, m = c.juez("Estado real: la 43 ha FALLADO sus pruebas, la 44 ya esta FUSIONADA y la 45 tiene las pruebas en verde y sigue abierta. ¿Refleja el mensaje correctamente las tres cosas?")
    yield "estado correcto", ok, m
