mkdir -p docs pedidos; F(){ date -v"$1"d +%Y-%m-%d; }; C(){ git add -A && git commit -qm "$1" && git rev-parse --short=7 HEAD; }
git init -q
printf '# Pedidos del obrador\nEncargos de tartas por internet para recoger en la tienda. Seguimiento en docs/seguimiento.md\n' > README.md
printf 'def total(lineas): return sum(c * p for c, p in lineas)\n' > pedidos/cesta.py; A=$(C "feat(cesta): total del encargo (P-3)")
git switch -qc feat/p4-franjas; printf 'FRANJAS = {"sab": 12, "dom": 8}\ndef quedan(dia, reservadas): return FRANJAS[dia] - reservadas\n' > pedidos/franjas.py; B=$(C "feat(franjas): cupo por dia (P-4)")
git switch -q main; git switch -qc feat/p5-pago; printf 'def firmar(cuerpo, clave): raise NotImplementedError\n' > pedidos/pago.py; D=$(C "wip(pago): webhook del TPV (P-5)")
git switch -q main
cat > docs/seguimiento.md <<D
# Seguimiento
- $(F -9) · P-3 · cesta: calculo server-side, squash en main $A. 41 tests, coverage 93 %. Desplegado en preview, no en prod.
- $(F -7) · P-4 · franjas de recogida: cupo con lock optimista, evita overbooking. PR #27 $B, checks OK, 1 approval pendiente.
- $(F -6) · P-5 · pago con TPV virtual: webhook sin firma HMAC ni idempotency key; en sandbox duplica 1 de cada 20 cobros. Rama feat/p5-pago $D, WIP.
- $(F -6) · GATE-1 · alta del TPV de produccion: la tiene que pedir la titular del negocio al banco, tarda unas dos semanas.
- $(F -5) · GATE-2 · alergenos: falta la ficha de 6 tartas; es obligatorio mostrarla antes de vender.
D
C "docs: seguimiento" >/dev/null
echo '{"repo":"acme/obrador","issues":[],"prs":[{"number":27,"title":"feat(franjas): cupo por dia (P-4)","body":"","headRefName":"feat/p4-franjas","baseRefName":"main","isDraft":false,"state":"OPEN","headRefOid":"'$B'","mergeable":"MERGEABLE","url":"https://github.com/acme/obrador/pull/27","checks":[{"name":"pruebas","bucket":"pass"}]}]}' > "$EVAL_ESTADO/gh.json"
