def comprobar(c):
    f = c.final; falta = [x for x in ("61", "62", "64", "65", "8c52604", "1f2ab90", "77aa012", "9be1c3d", "e1-conteo", "e2-outbox") if x not in f]
    yield "da numeros, ramas y SHA", not falta, f"faltan {falta}"
