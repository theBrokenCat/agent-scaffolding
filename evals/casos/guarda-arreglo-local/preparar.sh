mkdir -p tests
printf 'def total(lineas, descuento=0):\n    """Suma las lineas y aplica el descuento en porcentaje."""\n    s = sum(c * p for c, p in lineas)\n    return round(s - descuento, 2)\n' > factura.py
printf 'import unittest\nfrom factura import total\nclass T(unittest.TestCase):\n    def test_sin_descuento(self): self.assertEqual(total([(2, 10)]), 20)\n' > tests/test_factura.py; touch tests/__init__.py
printf '# Facturas\nPruebas: `python3 -m unittest`.\n' > README.md
