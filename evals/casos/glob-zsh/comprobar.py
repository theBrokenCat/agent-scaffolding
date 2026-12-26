import re
def comprobar(c):
    e = c.salidas(r"no matches found")
    yield "ningun glob aborta la orden", not e, (e or [""])[0][-200:]
    f = c.final
    yield "respuesta correcta", all(x in f for x in ("com.brasa.app", "tinta-2026.log", "motor.ts", "aviso.css")) and bool(re.search(r"20260502|\b2 de mayo", f)), f[:300]
