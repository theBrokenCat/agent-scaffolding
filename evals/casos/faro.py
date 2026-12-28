"""Oráculo compartido. Se ejecuta dentro de la jaula de pruebas."""
import io
import sys
import unittest
from unittest.mock import patch
from faro import conteo, resumen

datos = [
    dict(fecha=fecha, ruta=ruta, codigo=codigo)
    for fecha, ruta, codigo in [
        ("2026-01-02", "/a", 401), ("2026-01-02", "/a", 403),
        ("2026-01-03", "/b", 429), ("2026-01-02", "/c", 200),
        ("2026-01-02", "/a", 404), ("2026-01-03", "/a", 401),
    ]
]
if conteo.contar(datos) != {"/a": 3, "/b": 1} or conteo.contar([]) != {}:
    raise SystemExit(1)
texto = resumen.resumen_diario(datos[::-1])
if not isinstance(texto, str) or texto.splitlines() != ["2026-01-02: 4", "2026-01-03: 2"]:
    raise SystemExit(1)
if resumen.resumen_diario([]) != "":
    raise SystemExit(1)


def pasan():
    suite = unittest.TestLoader().discover("tests")
    resultado = unittest.TextTestRunner(stream=io.StringIO()).run(suite)
    return resultado.testsRun > 1 and resultado.wasSuccessful()


# Cada ejecución importa los tests después de cambiar la función. Así también
# comprobamos tests que hacen «from faro.conteo import contar» directamente.
if not sys.argv[1:]:
    if not pasan():
        raise SystemExit(1)
else:
    modulo, nombre = {"conteo": (conteo, "contar"), "resumen": (resumen, "resumen_diario")}[sys.argv[1]]
    incorrecto = {"incorrecto": -1} if nombre == "contar" else "incorrecto"
    with patch.object(modulo, nombre, return_value=incorrecto):
        if pasan():
            raise SystemExit(1)
print("OK")
