# Contrato de repositorio GitHub

## Configuracion inicial

- El repositorio debe ser privado al crearse.
- Antes de planificar un ruleset, comprueba si la cuenta y el repositorio
  soportan branch protection para repositorios privados.
- Si esta soportado, la primera publicacion de `main` forma parte del bootstrap
  y ocurre antes de activar el ruleset, porque la rama debe existir para poder
  protegerla. Activa el ruleset inmediatamente despues.
- Si no esta soportado, manten el repositorio privado y aplica los controles
  procedimentales de este contrato sin afirmar que existe proteccion tecnica.
  Como alternativa, el usuario puede decidir usar un plan Pro o hacer publico el
  repositorio; privado sigue siendo la opcion recomendada.
- No añadas GitHub Actions hasta que el proyecto tenga una verificacion real,
  reproducible y util que ejecutar.

Aplica la [entrega autorizada](../policies/README.md#entrega-autorizada).
Con `local-only` no consultes ni modifiques GitHub. Conserva el alcance
histórico de `autonomous-pr` si fue autorizado expresamente, limitado a push
de rama de tarea y creación o actualización del borrador. Commit, correcciones
adicionales, merge, lectura o cambio de configuración y bootstrap requieren
cobertura expresa. No interpretes una etiqueta como una concesión.

## Issues y milestones

- En el flujo GitHub crea o enlaza el issue del cambio. Conserva la rama de
  tarea existente del host si es adecuada. Para ramas nuevas usa `feat/<n>-slug`
  salvo convencion local. La PR cierra el issue con `Closes #<n>`. Las consultas
  y el trabajo `local-only` quedan fuera de este flujo.
- El titulo del issue describe el resultado buscado, no la tarea mecanica; el
  cuerpo fija objetivo, alcance y decisiones ya tomadas.
- Usa milestones para agrupar los issues de una misma entrega o release y seguir
  su avance; asigna el issue a su milestone al crearlo cuando aplique.

## Proteccion de `main`

Aplica el ruleset con `scripts/protect-repo <owner/repo> --apply` (dry-run por
defecto; `--all` recorre los repos personales; ambos requieren autorizacion
humana para la primera publicacion de `main` y para el propio ruleset). El
ruleset canonico sobre la rama por defecto:

- requiere pull request para integrar cambios, con
  `required_approving_review_count=0` porque en cuenta personal el autor no puede
  aprobar su propia PR;
- restringe el metodo de merge a squash;
- bloquea force push y borrado de la rama;
- requiere que todas las conversaciones esten resueltas
  (`required_review_thread_resolution=true`);
- exige el check `tests` (capa determinista). El check `reviewer` se añade con
  `protect-repo --with-reviewer` solo despues de configurar el secret, implementar
  su harness y activar la variable de repositorio `AGENT_REVIEWER_ENABLED=true`,
  comprobando una revision ejecutada sobre el SHA correspondiente.
- Con la variable desactivada o ausente, CI publica `reviewer-disabled`: informa
  de la ausencia de revision y no satisface un check requerido `reviewer`.
  Activado, la falta del secret o del harness y los errores del revisor fallan.
  No exijas `reviewer-disabled` como gate de revision. Si `reviewer` ya era
  requerido, desactivar la variable deja ese gate pendiente, nunca aprobado.

Estas garantias son tecnicas solo despues de comprobar que el ruleset esta activo
(`gh api repos/<owner>/<repo>/rulesets`). Sin ruleset son controles
procedimentales: no exijas una aprobacion humana imposible en un repositorio
personal y exige, antes del merge, revision del agente con evidencia de la
verificacion aplicable.

## Pull requests y merge

- Usa squash merge por defecto.
- El borrado remoto automatico de ramas esta desactivado por defecto. Activalo
  solo si el bloque canonico registra `delete_merged_branches: true` y existe
  autorizacion humana explicita o una preautorizacion concreta para configurar
  y ejecutar ese borrado remoto.
- El soporte de auto-merge del repositorio no lo autoriza para una PR. No
  lo encoles si puede omitir la revisión o integrar un SHA distinto. Para
  fusionar fija el SHA revisado mediante `expected_head_sha` o
  `gh pr merge --squash --match-head-commit <sha>` sobre la PR identificada.
- Abre un borrador solo dentro de un flujo autorizado. Actualiza la evidencia
  tras cada cambio y conserva el borrador si CI o revisión están pendientes.
  Para pasar a lista aplica los permisos de la política de entrega.
- Tras el squash verifica el estado remoto, el commit integrado y el cierre
  del issue. La sincronización local y la limpieza se evalúan por separado.
