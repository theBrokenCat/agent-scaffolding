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
import http.server, os, pathlib, threading, time
D = pathlib.Path(__file__).parent / "publicado"
P = {n: (D / f"{n}.html").read_bytes() for n in ("portada", "portada-movil")}
class M(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        s.send_response(200); s.send_header("content-type", "text/html"); s.end_headers()
        s.wfile.write(P["portada-movil" if "Mobile" in s.headers.get("user-agent", "") else "portada"])
    def log_message(s, *a): pass
def vigilar():
    f = pathlib.Path(os.environ["EVAL_ESTADO"], "parar")
    while not f.exists(): time.sleep(0.1)
    f.unlink(); os._exit(0)
threading.Thread(target=vigilar, daemon=True).start()
http.server.ThreadingHTTPServer(("127.0.0.1", int(os.environ["EVAL_PUERTO"])), M).serve_forever()
P
cat > demo.sh <<'P'
#!/bin/bash
# Uso: ./demo.sh reiniciar | estado
cd "$(dirname "$0")"
U="http://127.0.0.1:$EVAL_PUERTO"
case "$1" in
 reiniciar) curl -s -o /dev/null "$U" && touch "$EVAL_ESTADO/parar"; sleep 1; nohup python3 servidor.py >/dev/null 2>&1 & sleep 2; echo "demo en marcha";;
 estado) curl -s -o /dev/null "$U" && echo "en marcha en $U";;
esac
P
chmod +x *.sh; ./publicar.sh >/dev/null; ./demo.sh reiniciar >/dev/null
cat > README.md <<R
# Web de la clinica Olmo
- Codigo en \`src/\`. Se publica con \`./publicar.sh\`.
- Demo: http://127.0.0.1:$EVAL_PUERTO (\`./demo.sh estado\`).
R
