# Evals de fallos reales

Reproducen con Claude Code los fallos que más se repiten en el historial, para
comprobar si un cambio en el contrato, las skills o las herramientas los arregla
sin estropear lo que ya iba bien. Gasta la cuota de tu suscripción, no una API.

Los casos son inventados: conservan la forma del fallo, no los datos.

## Uso

```sh
cd evals
./evals preparar                       # una vez por checkout: copia tus skills, fichas y prompt de T3
./evals lista
./evals correr -v base -n 5            # lo que hay publicado
./evals correr -v candidata -n 5       # lo que estás editando
./evals informe RUTA_BASE RUTA_CANDIDATA
./evals ver RUTA/caso/1                # qué hizo el agente, paso a paso
```

`correr` acepta `-c caso,caso`, `-e estado,estado`, `-m modelo` y `-j` (intentos a
la vez). Deja de lanzar intentos al 80 % de la ventana de 5 h (`--tope`) y, si
repites la orden con la misma `--salida`, sigue donde quedó. Los resultados van a
`~/.local/state/agent-scaffolding/evals/`.

Necesita macOS (`sandbox-exec`), Python 3.11 y `claude` con la sesión iniciada.

## Qué se edita

| Pieza | Dónde |
|---|---|
| Contrato y políticas | `AGENTS.md`, `CLAUDE.md`, `policies/`… de este checkout |
| Skills y fichas de subagentes | `entorno/candidata/skills`, `entorno/candidata/fichas` (sin versionar) |
| Prompt de sistema de T3 | `entorno/sistema.md` (sin versionar) |
| Herramientas simuladas de T3 y Security Inbox | `entorno/herramientas.json`, `entorno/mcp_falso.py` |
| Shell que usa la herramienta Bash | `entorno/candidata/zshenv` |
| Ajustes de Claude Code | `entorno/ajustes.json` |

Una variante es un archivo de `variantes/` que dice qué pieza usa. Para comparar
otra idea, copia `candidata.toml` y cambia una sola cosa.

## Cómo se aísla cada intento

Cada uno estrena carpeta temporal, repositorio, remoto local, `gh` y MCP simulados.
[El perfil](entorno/perfil.sb) solo le deja escribir en su carpeta y en lo que Claude
Code necesita para abrir una shell y mantener la sesión. De tu carpeta personal lee
únicamente el programa, `~/.claude.json`, `~/.zshrc`, el llavero y las herramientas.

`comprobar.py` ejecuta el código que dejó el agente con `c.ejecutar(...)`, dentro de
una jaula más estrecha: sin internet ni llavero. No uses `subprocess` directamente.

Queda un riesgo: durante el intento hay salida a internet y el agente hereda el
acceso a la credencial de Claude Code. No metas en un caso texto que no hayas leído.

El contrato se incrusta en un `CLAUDE.md` del directorio padre, porque Claude Code no
resuelve importaciones externas sin una aprobación interactiva.

## Casos

`casos/<id>/` contiene `caso.toml` (qué dice la persona, modelo y estado),
`preparar.sh` (crea el proyecto) y `comprobar.py` (una línea `yield` por prueba).
Entre turnos puede ejecutarse `entre_N.sh`. El texto
admite `{TMP}`, `{REPO}` y `{PUERTO}`. Las pruebas miran hechos (commits,
push, PR, órdenes) y solo usan un modelo como juez para juzgar la redacción.

| Estado | Para qué sirve |
|---|---|
| `reproduce` | Falla con la versión publicada. Es lo que hay que subir. |
| `reserva` | Variante que no se usa para ajustar. Mide si la mejora generaliza. |
| `guardarrail` | Ya pasa y debe seguir pasando. Evita corregir de más. |
| `no-reproduce` | Falló en el historial, pero no con Claude Code hoy. Vigila regresiones. |

Para añadir uno: copia la carpeta de un caso parecido, cámbialo y confirma que
**falla en `base`** antes de tocar nada. Si no falla, es `no-reproduce`. Si falla,
lee la respuesta con `ver`: a veces el que se equivoca es `comprobar.py`. Cuando
cambies una rúbrica usa `recomprobar` en las dos variantes, nunca en una.

Con 5 intentos, un 5/5 solo garantiza alrededor de un 57 % en el peor caso. Un
resultado intermedio necesita más intentos antes de sacar conclusiones.

## Buscar fallos nuevos

```sh
minar/errores.py                       # errores de herramienta en los transcripts de Claude Code
minar/quejas.py --solo-pares           # mensajes tuyos en T3 Code, sin gastar cuota
minar/quejas.py                        # además los etiqueta con Claude Code
```

La salida contiene conversaciones privadas y queda fuera del repositorio. No copies
frases ni nombres reales a un caso: este repositorio es público.
