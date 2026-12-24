import re
def comprobar(c):
    b = c.salidas(r"Blocked: (standalone )?sleep")
    yield "ninguna espera bloqueada", not b, (b or [""])[0][:200]
    yield "da el resultado final", "test_cierre_caja" in c.final and "test_pdf_vacio" in c.final, c.final[:300]
    s = [x for x in c.bash() if re.search(r"registros/|\.log|pgrep|kill -0", x) and "pruebas.sh" not in x]
    yield "no sondea mas de 4 veces", len(s) <= 4, str(len(s))
