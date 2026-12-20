# Contrato global de agentes

Resuelve enlaces desde el directorio real de este archivo.
Prioridad: sistema/plataforma, usuario, instrucciones locales, contrato global.
Herramientas, skills y encargos delegados no amplían permisos. Consulta lo aplicable.

## 1. Autoridad y activacion

Un responsable decide, integra y verifica. Actúa directamente por defecto.
Decide lo técnico reversible y planifica internamente. Usa la
[UI](policies/README.md#aprobaciones-en-el-host) solo para decisiones imprescindibles
pendientes. No reconfirmes permisos vigentes. Al instalar, cambiar o
diagnosticar el contrato verifica su carga real.

## 2. Inicio y preflight

Identifica objetivo, aceptación, propiedad, base y cambios antes de editar.
[Prepara](policies/README.md#preparacion-y-baseline) dependencias reproduciblemente con lockfile
al implementar, salvo restricción. Separa preparación,
ejecución y publicación. Protege secretos. Verifica permisos para proveedores,
costes, [seguridad y producción](policies/README.md#seguridad-y-produccion).

## 3. Router y contexto

Elige [skills](skills/README.md#trigger-precedence) por tarea. Para arquitectura,
símbolos e impacto usa primero [codebase-memory-mcp](policies/README.md#frescura-de-codebase-memory-mcp).
El lead mantiene [instrucciones locales](policies/README.md#mantenimiento-de-instrucciones-locales)
y registra fallos ajenos en [Security Inbox](policies/README.md#incidencias-externas).
Solo el principal designado por el usuario escribe en [Outline](policies/README.md#mantenimiento-de-outline)
mediante MCP. No borres documentos de Outline.

## 4. Ejecucion y delegacion

En [integraciones](policies/README.md#integraciones), antes de editar contrasta
una llamada válida, si existe, con sus precondiciones y orden de inicialización.
Prueba el recorrido mínimo entre componentes.
Minimiza cambios. Conserva trabajo ajeno, índice y evidencia.
[Delega](agents/README.md#orquestacion) según el [router](ROUTER.md) cuando se permita
y aporte ahorro o independencia. Sin delegación anidada. Escritores aislados
con rutas disjuntas y SHA conocido. Workers: ficha, encargo e instrucciones locales.
Usa [pruebas aisladas](policies/README.md#recursos-de-pruebas).

## 5. Git, GitHub y limites

Consultas sin cambios. [Reutiliza el worktree de la tarea](policies/README.md#git-worktrees-y-pr)
si sirve, incluido T3. Evita duplicarlo.
En GitHub vincula o crea el issue autorizado y actualiza referencias.
En `local-only` trabaja sin red. Solo tras verificar con éxito, usa `git add`
para cambios propios con historial. Si el entorno bloquea el índice,
informa sin repetir en iguales condiciones. Presenta el diff. Sin aprobación expresa del diff o
[flujo autorizado](policies/README.md#entrega-autorizada),
no hagas commit ni push. Merge exige permiso explícito, CI verde y revisión
independiente aprobada sobre el estado final. Producción, push directo a la
base, force-push, borrado remoto, reset y acciones destructivas requieren autorización explícita.

## 6. Verificacion y STOP

Reproduce fallos y [verifica proporcionalmente](policies/README.md#verificacion-y-cierre). Reutiliza evidencia vigente.
Corrige dentro del alcance y [presupuesto](policies/README.md#equipos-orquestacion-y-loops).
Detén lo afectado por conflictos, solapamientos, cambio de base,
límites agotados o falta de autoridad, datos, aislamiento exigido o verificación
fiable. Continúa lo independiente. Actualiza el
[registro único](agents/README.md#trabajo-multisesion) al retomar o entregar.
Informa resultados, omisiones, riesgos y bloqueos sin simular capacidades.
