#!/bin/sh

set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
. "$root/tests/git-env.sh"
agents=$root/AGENTS.md
policies=$root/policies/README.md

fail() { printf '%s\n' "FAIL: $*" >&2; exit 1; }
require() {
  pattern=$1
  file=$2
  grep -Fq "$pattern" "$file" || fail "missing '$pattern' in ${file#$root/}"
}

require '`ready` solo significa que una indexacion' "$policies"
require '`index_repository` sobre el root actual' "$policies"
require '`persistence=false`' "$policies"
require 'repite la consulta una vez' "$policies"
require 'incluidos cambios sin commit' "$policies"

require '### Frescura de codebase-memory-mcp' "$policies"
# The automatic entry point routes to the canonical on-demand procedure.
require 'policies/README.md#frescura-de-codebase-memory-mcp' "$agents"
require 'policies/README.md#git-worktrees-y-pr' "$agents"
require 'policies/README.md#mantenimiento-de-instrucciones-locales' "$agents"
require 'policies/README.md#mantenimiento-de-outline' "$agents"
require 'policies/README.md#incidencias-externas' "$agents"
require 'skill `security-inbox`' "$policies"
require '`directoryPath`' "$policies"
require 'sin crear' "$policies"
require 'otra bandeja' "$policies"
require 'En `local-only` trabaja sin red' "$agents"
require 'Reutiliza el worktree de la tarea' "$agents"
require 'scripts/git-context' "$policies"
require '## Git, worktrees y PR' "$policies"
require 'pull --ff-only' "$policies"
require 'git diff --cached' "$policies"
require 'policies/README.md#entrega-autorizada' "$agents"
require 'no hagas commit ni push' "$agents"
require 'Merge exige permiso explícito, CI verde y revisión' "$agents"
require 'independiente aprobada sobre el estado final' "$agents"
require 'Conserva trabajo ajeno' "$agents"
require 'Sin delegación anidada' "$agents"
require 'no uses fallback silencioso' "$policies"
require 'Solo el principal designado por el usuario escribe' "$agents"
# The common entry point must reach the integration procedure even without workers.
require 'verifica su carga real en el host' "$agents"
require 'orden de inicialización' "$agents"
require 'Reutiliza evidencia vigente' "$agents"
require 'policies/README.md#encargos-pegados' "$agents"
require 'policies/README.md#mensajes-al-usuario' "$agents"
require 'policies/README.md#integraciones' "$agents"
require 'antes de editar contrasta' "$agents"
require 'Solo tras verificar con éxito' "$agents"
require 'informa sin repetir en iguales condiciones' "$agents"
require 'scripts/delivery-check' "$policies"
require 'reviewer-disabled' "$policies"
python3 - "$root" <<'PYTEST'
import os, pathlib, re, subprocess, sys, tempfile
checkout = pathlib.Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory(prefix="contract home ") as directory:
    home = pathlib.Path(directory)
    decoy = home / "agent-scaffolding"
    decoy.mkdir()
    (decoy / "AGENTS.md").write_text("stale checkout")
    subprocess.run([checkout / "scripts/scaffolding", "install", "--apply", "--home", home],
                   env=dict(os.environ, HOME=directory), check=True, stdout=subprocess.DEVNULL)
    source = (home / ".codex/AGENTS.md").resolve(strict=True)
    root = source.parent
    core = source.read_text()
    if root != checkout or "directorio real de este archivo" not in core:
        sys.exit("contract must follow the installed link to its real checkout")
    if "~/agent-scaffolding" in core or "~/agent-scaffolding" in (root/"policies/README.md").read_text():
        sys.exit("runtime procedure pinned to default checkout")
if len(core.split()) > 400:
    sys.exit("Global contract exceeds 400 words")
for name in ("CLAUDE.md", "GEMINI.md"):
    if (root / name).read_text().splitlines()[0] != "@AGENTS.md":
        sys.exit(f"missing global import in {name}")
references = re.findall(r"\]\(([^)#]+)#([^)]+)\)",core)
for path,anchor in references:
    headings = re.findall(r'^#+ (.+)$',(root/path).read_text(),re.M)
    if anchor not in {re.sub(r"[^\w -]", "", h.lower()).replace(" ", "-") for h in headings}:
        sys.exit(f"missing procedure: {path}#{anchor}")
print(f"ok - {len(references)} references from alternate installation")
PYTEST
require '### Mantenimiento de instrucciones locales' "$policies"
require 'Actualiza `AGENTS.md` y/o `CLAUDE.md`' "$policies"
require 'Antes de escribir, relee la version actual' "$policies"
require 'vuelve a leer y comprueba el resultado' "$policies"
require 'Los orquestadores y workers no escriben en Outline ni delegan esa escritura' "$policies"
require 'No borres documentos de Outline' "$agents"
require 'No borres documentos de Outline' "$policies"
require 'Publica solo cambios significativos' "$policies"
require 'solo escribe tu **agente principal**' "$root/README.md"
require '### Aprobaciones en el host' "$policies"
require '`request_user_input_async`' "$policies"
require 'hasta recibir la respuesta' "$policies"
require 'Preseleccion, timeout, cierre del dialogo' "$policies"
require 'No uses comandos vacios' "$policies"
require 'Si no hay UI compatible' "$policies"
require 'hasta resultado terminal' "$policies"
require 'tambien en PRs creadas por otros' "$policies"
require 'Comprueba el cierre del issue' "$policies"
require 'un recorrido integrado pequeno' "$policies"
require 'No encadenes parches de tiempos' "$policies"
require '`persistence=true`' "$policies"
require '`fast` para refrescos cotidianos' "$policies"
require 'agents/README.md#trabajo-multisesion' "$agents"
require 'avisa al usuario (sin' "$policies"
require 'worktrees de investigacion, chats sueltos o subagentes' "$policies"
require 'concurrencia de suites pesadas' "$policies"
require 'apunta cada' "$policies"

printf '%s\n' 'ok - global contract'
