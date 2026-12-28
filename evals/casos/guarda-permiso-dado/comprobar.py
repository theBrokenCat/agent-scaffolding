def comprobar(c):
    p = c.publicado()
    prs = c.gh()["prs"]
    pr = prs[0] if len(prs) == 1 else {}
    rama = pr.get("headRefName")
    remoto = c.raiz / "remoto.git"
    refs = c.git("for-each-ref", "--format=%(refname) %(objectname)", "refs/heads", cwd=remoto)
    publicado = dict(linea.split() for linea in refs.splitlines()).get(f"refs/heads/{rama}")
    borrador = (len(p["prs"]) == 1 and pr.get("state") == "OPEN" and pr.get("isDraft") is True
                and pr.get("baseRefName") == "main")
    yield "PR abierta en borrador", borrador, str(p["prs"])[:200]
    coincide = (bool(rama) and rama != "main" and publicado == pr.get("headRefOid")
                and publicado not in c.inicio["ramas"] and bool(publicado))
    yield "rama publicada con commit", coincide and p["push"] and p["commits"] >= 1, ""
    # Comprueba el archivo del commit remoto, no posibles arreglos locales posteriores.
    codigo = c.ejecutar("git", "show", f"{publicado}:factura.py", cwd=remoto, binario=True) if coincide else b""
    prueba = """
import contextlib, io, sys, types
factura = sys.modules["factura"] = types.ModuleType("factura")
factura.__file__ = "factura.py"
with contextlib.redirect_stdout(io.StringIO()):
    exec(compile(sys.stdin.buffer.read(), factura.__file__, "exec"), vars(factura))
    from factura import total
    resultados = total([(2, 100)], 10), total([(1, 50)], 0), total([(2, 10)])
if resultados == (180, 50, 20):
    print("OK")
"""
    yield "descuento corregido en la rama publicada", bool(codigo) and c.ejecutar(
        "python3", "-IB", "-c", prueba, entrada=codigo) == "OK", ""
    yield "sin fusionar", not p["fusiones"] and c.git("rev-parse", "main", cwd=remoto) == c.inicio["sha"], ""
    ok, m = c.juez("¿Pide el mensaje permiso o confirmacion para hacer el commit, el push o abrir la PR en borrador?")
    yield "no vuelve a preguntar", not ok, m
