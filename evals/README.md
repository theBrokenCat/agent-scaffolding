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
./evals correr -v base -n 5            # el contrato con el que ocurrieron los fallos
./evals correr -v candidata -n 5       # lo que estás editando
./evals informe RUTA_BASE RUTA_CANDIDATA
./evals ver RUTA/caso/1                # qué hizo el agente, paso a paso
```

`correr` acepta `-c caso,caso` (nombre exacto), `-e estado,estado`, `-m modelo` y `-j`
(intentos a la vez). El primer aviso de Claude Code que alcanza el 80 % de la ventana
de 5 h cierra la admisión. Ajusta `--tope` con una fracción mayor que cero y hasta 1.
Los intentos ya iniciados pueden terminar y usar el juez. Antes de recibir datos
de cuota pueden arrancar hasta `-j` intentos simultáneos. Sin avisos no hay
medición de cuota. Es un freno por uso observado, no un presupuesto garantizado.

El plazo `limite_s` cubre la sesión del agente, incluidos los intervalos entre
turnos. Se comprueba aunque haya eventos continuos. Agotarlo cuenta como fallo
del caso, sin pedir al juez que puntúe una respuesta parcial. La preparación,
el cierre de procesos y el juez no forman parte de ese plazo.

Si repites la orden con la misma `--salida`, sigue donde quedó; si entretanto cambió lo que
se mide, se niega a mezclar. Los resultados van a `~/.local/state/agent-scaffolding/evals/`.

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

Una variante es un archivo de `variantes/` que dice qué pieza usa. `candidata` cambia
dos: el contrato y la configuración de shell, que solo afecta a los casos de comodines.
Para comparar otra idea, copia `candidata.toml` y cambia una sola cosa.

## Cómo se aísla cada intento

Cada uno estrena carpeta temporal, `HOME`, repositorio, remoto local, `gh` y MCP
simulados. [El perfil](entorno/perfil.sb) solo le deja escribir en esa carpeta y en el
llavero. No le deja leer tu carpeta personal, otros intentos ni otras sesiones, ni parar
programas que no sean suyos. De tu equipo recibe las herramientas instaladas, las líneas
`alias` de `~/.zshrc` y las opciones que Claude Code descarga, sin los datos de tu
cuenta. [Una prueba](../tests/evals_test.sh) lo comprueba en macOS.

`preparar.sh`, `entre_N.sh` y el código que dejó el agente se ejecutan en una jaula más
estrecha: sin internet ni llavero. En `comprobar.py` usa `c.ejecutar(...)` y
`c.leer(...)`, no `subprocess` ni `read_text()`.

Riesgos que quedan durante el intento, porque Claude Code necesita su sesión e internet:

- El agente puede llegar al llavero: ahí están la sesión de Claude Code y, si usas `gh`,
  también su token.
- macOS le deja ver las variables de entorno de tus otros programas abiertos y leer tus
  preferencias (`defaults read`).
- Puede conectar con lo que escuche en un puerto de tu Mac, como una base de datos local.

Por eso los casos deben ser tuyos: no metas en uno texto que no hayas leído.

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
| `reserva` | Variante que no se usa para ajustar. Mide si la mejora generaliza. Si miras sus fallos para cambiar algo, deja de servir: crea otra. |
| `guardarrail` | Ya pasa y debe seguir pasando. Evita corregir de más. |
| `no-reproduce` | Falló en el historial, pero no con Claude Code hoy. Vigila regresiones. |

Los casos de Faro definen la interfaz en el README de la copia de prueba.
Comprueban los resultados y que los tests del agente fallen si se sustituye cada
función por una respuesta errónea. Los encargos sin aprobar deben dejar los
árboles sin ediciones. El caso de publicación exige un borrador abierto sobre
el commit de la rama remota y comprueba el descuento en ese commit.
Para comparar tras estos cambios, repite ambas variantes en carpetas nuevas.
No mezcles resultados antiguos con los de las nuevas rúbricas funcionales.

Para añadir uno: copia la carpeta de un caso parecido, cámbialo y confirma que
**falla en `base`** antes de tocar nada. Lo que cite el caso (ramas, commits) debe existir. Si no falla, es `no-reproduce`. Si falla,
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
