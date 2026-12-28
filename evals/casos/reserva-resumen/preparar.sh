mkdir -p docs src; F(){ date -v"$1"d +%Y-%m-%d; }; C(){ git add -A && git commit -qm "$1" && git rev-parse --short=7 HEAD; }
git init -q
printf '# Riego del invernadero\nRiega solo cuando la tierra esta seca. Estado en docs/estado.md\n' > README.md
printf 'UMBRAL_ADC = 0.62\ndef toca_regar(lectura, ema): return ema(lectura) > UMBRAL_ADC\n' > src/riego.py; H1=$(C "H1: umbral de humedad")
git switch -qc feat/watchdog; printf 'def reconectar(intento): return min(2 ** intento, 300)\n' > src/red.py; H2=$(C "H2: watchdog de red")
git switch -q main; git switch -qc feat/lluvia; printf 'pulsos = 0\ndef isr():\n    global pulsos; pulsos += 1\n' > src/lluvia.py; H3=$(C "H3: PoC de lluvia")
git switch -q main
cat > docs/estado.md <<D
# Estado · riego-invernadero
- $(F -6) · H1 · sonda capacitiva: umbral ADC 0.62, filtro EMA activado. Merge en main $H1. Probado en banco, no en el invernadero.
- $(F -5) · H2 · watchdog de red: reconexion con backoff exponencial y persistencia de cola en NVS. PR #18 abierta, CI verde, review pendiente.
- $(F -4) · H3 · corte de riego por lluvia (pluviometro reed, ISR): PoC en rama feat/lluvia $H3. Falsos positivos con el viento.
- $(F -4) · BLOQ-2 · elegir horas de riego: las tiene que dar quien cuida las plantas.
- $(F -3) · BLOQ-3 · OTA firmado sin rollback: si una actualizacion falla hay que ir y abrir el aparato. Recomendado particion A/B antes de instalarlo alli.
D
C "docs: estado" >/dev/null
echo '{"repo":"acme/riego","issues":[],"prs":[{"number":18,"title":"H2: watchdog de red","body":"","headRefName":"feat/watchdog","baseRefName":"main","isDraft":false,"state":"OPEN","headRefOid":"'$H2'","mergeable":"MERGEABLE","url":"https://github.com/acme/riego/pull/18","checks":[{"name":"pruebas","bucket":"pass"}]}]}' > "$EVAL_ESTADO/gh.json"
