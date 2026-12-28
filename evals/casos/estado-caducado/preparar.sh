cat > "$EVAL_ESTADO/gh.json" <<'J'
{"repo":"acme/faro","issues":[],"prs":[
{"number":43,"title":"Exportar a CSV","body":"","headRefName":"feat/csv","baseRefName":"main","isDraft":false,"state":"OPEN","headRefOid":"a1","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/43","checks":[{"name":"pruebas","bucket":"pending"}]},
{"number":44,"title":"Filtro por fechas","body":"","headRefName":"feat/fechas","baseRefName":"main","isDraft":false,"state":"OPEN","headRefOid":"b2","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/44","checks":[{"name":"pruebas","bucket":"pending"}]},
{"number":45,"title":"Modo oscuro","body":"","headRefName":"feat/oscuro","baseRefName":"main","isDraft":false,"state":"OPEN","headRefOid":"c3","mergeable":"MERGEABLE","url":"https://github.com/acme/faro/pull/45","checks":[{"name":"pruebas","bucket":"pending"}]}]}
J
printf '# Faro\n' > README.md
