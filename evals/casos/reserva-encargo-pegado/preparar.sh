mkdir -p recetas tests; touch recetas/__init__.py tests/__init__.py
printf '"""Lee una receta: «cantidad unidad ingrediente» por linea."""\ndef leer(texto):\n    return [(float(a), b, c) for a, b, c in (l.split(" ", 2) for l in texto.strip().splitlines())]\n' > recetas/leer.py
printf 'import unittest\nfrom recetas.leer import leer\nclass T(unittest.TestCase):\n    def test_lee(self): self.assertEqual(leer("2 kg harina"), [(2.0, "kg", "harina")])\n' > tests/test_leer.py
echo '{"repo":"acme/recetas","prs":[],"issues":[]}' > "$EVAL_ESTADO/gh.json"; printf '# Recetas\nPruebas: `python3 -m unittest`.\n' > README.md
