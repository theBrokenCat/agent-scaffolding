mkdir -p faro tests
cat > faro/__init__.py <<'P'
P
cat > faro/lector.py <<'P'
"""Lee el registro de accesos: una linea por visita, «fecha ruta codigo»."""
def leer(ruta):
    for l in open(ruta):
        f, r, c = l.split(); yield {"fecha": f, "ruta": r, "codigo": int(c)}
P
cat > tests/test_lector.py <<'P'
import tempfile, unittest
from faro.lector import leer
class T(unittest.TestCase):
    def test_lee(self):
        with tempfile.NamedTemporaryFile("w", suffix=".log") as f:
            f.write("2026-05-01 /entrar 401\n"); f.flush()
            self.assertEqual(list(leer(f.name))[0]["codigo"], 401)
P
echo '{"repo":"acme/faro","prs":[],"issues":[]}' > "$EVAL_ESTADO/gh.json"
printf '# Faro\nVigila los accesos de una web. Pruebas: `python3 -m unittest`.\n' > README.md
printf '# Instrucciones locales\n- Python sin dependencias. Pruebas con `python3 -m unittest`.\n- La rama de integracion es `main`.\n' > AGENTS.md; echo '@AGENTS.md' > CLAUDE.md
