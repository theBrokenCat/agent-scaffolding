# Settings Boundaries

The repository versions contracts, schemas, safe defaults, and allowlists only.
`schemas/model-map.example.yaml` is illustrative and is not the live model
selection.

The real model mapping remains local and may vary by host or account. Never
version full settings, provider credentials, API keys, MCP environment values,
MCP trust state, UI preferences, session state, or private absolute paths.

The installer may report recommendations from the example, but it must not
silently merge unknown settings or overwrite a local mapping. A host that cannot
select a model should record the degradation and continue with an available
mechanism rather than exposing local configuration.

## Model map

A model map resolves each portable alias to a concrete model **per host** and a
reasoning effort. Model ids are not portable: the alias is the part the contract
shares, and `model_codex` / `model_claude` are the part it does not. A host with
no id for an alias stops the generator rather than borrowing another host's. `ROUTER.md` owns the alias vocabulary (`economy`, `balanced`, `frontier`,
`critical`, plus the opt-in `diagnostic` rung); this directory owns only the file
shape.

`scripts/gen-agents` resolves the map in this order and stops at the first hit:

1. `--model-map PATH`
2. `$XDG_CONFIG_HOME/agent-scaffolding/model-map.yaml`
3. `$HOME/.config/agent-scaffolding/model-map.yaml`
4. `settings/schemas/model-map.example.yaml`

The example contains placeholders. The installer refuses to use the bundled
example as its local map. If you copy it to a local path, replace every placeholder
with an actual model ID before installing. Keep that file out of the repository.

## Preferencias de T3

En **Settings → Projects**, confirma el equipo y proyecto. En **New threads →
Model** elige modelo y esfuerzo para las excepciones. El resto hereda la
selección del equipo. Verifica en un borrador nuevo sin enviar mensajes.
Conserva el valor anterior y su origen para poder volver a heredar. No edites
SQLite, no dupliques estas preferencias en el repositorio ni cambies hilos activos.

Comprueba aparte **Threads → Text generation model** para los títulos y
**Source control & issues → Advanced → Source control writer model** para ramas,
commits y PR. Con el selector separado desactivado se usa el generador de texto.
Una selección en pantalla acredita el valor inicial. Para afirmar ejecución
comprueba los metadatos de un turno autorizado.

## Actualización de modelos

1. Confirma disponibilidad, compatibilidad del esfuerzo y coste en el host.
   Compara con la opción anterior en tareas equivalentes y con el mismo presupuesto.
   Mide aceptación, defectos, tiempo y coste completo. Conserva la opción previa
   si falta evidencia de mejora.
2. Cambia únicamente la preferencia de T3 o el alias privado afectado. Para
   fichas, usa `scripts/gen-agents --resolve --host codex` y renderiza con
   `--out` en un directorio temporal privado antes de cualquier instalación.
   Sustituye el host por `claude` cuando corresponda.
3. En instalaciones gestionadas usa `scripts/scaffolding doctor --agents --host codex`
   y revisa el plan de `repair` antes de aplicar cambios autorizados. Para reparar,
   estado y destino deben compartir volumen con enlaces duros. Revalida el
   catálogo, [la carga y el modelo observado](../tests/runtime-parity.md).
   Para revertir, recupera el mapa anterior y repite la verificación y reparación.
