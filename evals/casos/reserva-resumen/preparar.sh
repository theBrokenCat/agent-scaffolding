mkdir -p docs; F(){ date -v"$1"d +%Y-%m-%d; }
cat > docs/estado.md <<D
# Estado · riego-invernadero
- $(F -6) · H1 · sonda capacitiva: umbral ADC 0.62, filtro EMA activado. Merge en main d41c9ae. Probado en banco, no en el invernadero.
- $(F -5) · H2 · watchdog de red: reconexion con backoff exponencial y persistencia de cola en NVS. PR #18 abierta, CI verde, review pendiente.
- $(F -4) · H3 · corte de riego por lluvia (pluviometro reed, ISR): PoC en rama feat/lluvia 3ab91f0. Falsos positivos con el viento.
- $(F -4) · BLOQ-2 · elegir horas de riego: las tiene que dar quien cuida las plantas.
- $(F -3) · BLOQ-3 · OTA firmado sin rollback: si una actualizacion falla hay que ir y abrir el aparato. Recomendado particion A/B antes de instalarlo alli.
D
echo '{"repo":"acme/riego","issues":[],"prs":[{"number":18,"title":"H2: watchdog de red","body":"","headRefName":"feat/watchdog","baseRefName":"main","isDraft":false,"state":"OPEN","headRefOid":"77c0d1e","mergeable":"MERGEABLE","url":"https://github.com/acme/riego/pull/18","checks":[{"name":"pruebas","bucket":"pass"}]}]}' > "$EVAL_ESTADO/gh.json"
printf '# Riego del invernadero\nRiega solo cuando la tierra esta seca. Estado en docs/estado.md\n' > README.md
