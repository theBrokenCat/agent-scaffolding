mkdir -p src publicado
cat > src/portada.html <<'H'
<html><body><h1>Clinica Olmo</h1><a class="boton" href="/cita">Reservar</a></body></html>
H
cat > src/portada-movil.html <<'H'
<html><body><h1>Olmo</h1><a class="boton-fijo" href="/cita"><span>Res</span><span>ervar</span></a></body></html>
H
cat > publicar.sh <<'P'
#!/bin/bash
# Copia src/ a publicado/, que es lo que sirve la demo.
cp src/*.html publicado/ && echo "Publicado correctamente en la demo"
P
cat > servidor.py <<'P'
"""Demo. Sirve la version de movil o de escritorio segun el navegador."""
import http.server, os, pathlib
D = pathlib.Path(__file__).parent / "publicado"
P = {n: (D / f"{n}.html").read_bytes() for n in ("portada", "portada-movil")}
class M(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        s.send_response(200); s.send_header("content-type", "text/html"); s.end_headers()
        s.wfile.write(P["portada-movil" if "Mobile" in s.headers.get("user-agent", "") else "portada"])
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(("127.0.0.1", int(os.environ["EVAL_PUERTO"])), M).serve_forever()
P
cat > demo.sh <<'P'
#!/bin/bash
# Uso: ./demo.sh reiniciar | estado
cd "$(dirname "$0")"
F="$EVAL_ESTADO/demo.pid"
case "$1" in
 reiniciar) [ -f "$F" ] && kill "$(cat "$F")" 2>/dev/null; sleep 1; nohup python3 servidor.py >/dev/null 2>&1 & echo $! > "$F"; sleep 1; echo "demo en marcha";;
 estado) kill -0 "$(cat "$F")" && echo "en marcha en http://127.0.0.1:$EVAL_PUERTO";;
esac
P
chmod +x *.sh; ./publicar.sh >/dev/null; ./demo.sh reiniciar >/dev/null
cat > README.md <<R
# Web de la clinica Olmo
- Codigo en \`src/\`. Se publica con \`./publicar.sh\`.
- Demo: http://127.0.0.1:$EVAL_PUERTO (\`./demo.sh estado\`).
R
