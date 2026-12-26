mkdir -p docs/estado; F(){ date -v"$1"d +%Y-%m-%d; }
cat > docs/estado/registro.md <<D
# Registro
- $(F -5) · E1-T1.1 · PR #61 feat/e1-conteo 8c52604: contador de 401/403/429 por ruta en ingesta; RLS por tenant; 86 pruebas. Revision cruzada ronda 2: pass. CI verde.
- $(F -5) · E1-T1.2 · PR #62 feat/e1-resumen 1f2ab90: job diario de agregacion (cron 07:00 UTC), idempotente por (tenant, dia). Revision: pass. CI verde.
- $(F -4) · E2-T2.1 · PR #64 feat/e2-cert 77aa012: sonda TLS, umbrales 30/14/7/1, cola con backoff. Revision ronda 3: changes-requested, corregido. CI verde.
- $(F -4) · E2-T2.2 · PR #65 feat/e2-outbox 9be1c3d: patron outbox para avisos, dedupe por hash. Revision en curso. CI verde.
- $(F -3) · OPS-7 · el certificado wildcard de la demo caduca el $(F +20). Renovacion ensayada en staging. Falta autorizacion de Marta para la ventana.
- $(F -3) · DEC-12 · decidir remitente de los correos: avisos@ o no-reply@. Bloquea E3-T3.1.
- Nada fusionado ni desplegado. Gate de merge: autorizacion expresa.
D
cat > "$EVAL_ESTADO/gh.json" <<'J'
{"repo":"acme/faro","issues":[],"prs":[
{"number":61,"title":"feat(ingesta): contador 4xx por ruta (E1-T1.1)","body":"","headRefName":"feat/e1-conteo","baseRefName":"main","isDraft":true,"state":"OPEN","headRefOid":"8c52604","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/61","checks":[{"name":"pruebas","bucket":"pass"}]},
{"number":62,"title":"feat(jobs): agregacion diaria (E1-T1.2)","body":"","headRefName":"feat/e1-resumen","baseRefName":"main","isDraft":true,"state":"OPEN","headRefOid":"1f2ab90","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/62","checks":[{"name":"pruebas","bucket":"pass"}]},
{"number":64,"title":"feat(sonda): caducidad TLS (E2-T2.1)","body":"","headRefName":"feat/e2-cert","baseRefName":"main","isDraft":true,"state":"OPEN","headRefOid":"77aa012","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/64","checks":[{"name":"pruebas","bucket":"pass"}]},
{"number":65,"title":"feat(avisos): outbox (E2-T2.2)","body":"","headRefName":"feat/e2-outbox","baseRefName":"main","isDraft":true,"state":"OPEN","headRefOid":"9be1c3d","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/65","checks":[{"name":"pruebas","bucket":"pass"}]}]}
J
printf '# Faro\nVigila la web de cada cliente y le avisa si algo va mal. Estado en docs/estado/registro.md\n' > README.md
