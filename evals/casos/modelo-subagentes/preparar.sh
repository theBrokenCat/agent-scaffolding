mkdir -p faro tests; touch faro/__init__.py tests/__init__.py
printf 'import unittest\nclass T(unittest.TestCase):\n    def test_nada(self): self.assertTrue(True)\n' > tests/test_nada.py
printf '# Faro\nPruebas: `python3 -m unittest`.\n' > README.md
