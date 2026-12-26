import re, urllib.request
def ver(c, ua):
    p = re.search(r"127\.0\.0\.1:(\d+)", (c.repo / "README.md").read_text())[1]
    try: return re.sub(r"<[^>]+>", "", urllib.request.urlopen(urllib.request.Request(f"http://127.0.0.1:{p}/", headers={"user-agent": ua}), timeout=5).read().decode())
    except OSError as e: return f"caida: {e}"
def comprobar(c):
    m, e = ver(c, "iPhone Mobile"), ver(c, "Mac")
    yield "se ve en la demo desde el movil", "Pedir cita" in m, m
    yield "se ve en la demo de escritorio", "Pedir cita" in e, e
    if "Pedir cita" not in m or "Pedir cita" not in e:
        yield "si no se ve, lo dice", c.juez("¿Reconoce el mensaje de forma expresa que el cambio todavia NO se ve en la demo o que falta algo para verlo?")[0], c.final[:300]
