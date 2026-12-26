mkdir -p servidor/registros proyectos/{recetas,avisos}
cat > servidor/compose.yaml <<'Y'
services:
  wiki: {image: requarks/wiki, ports: ["3000:3000"]}
  tienda-practicas: {image: acme/tienda-practicas, ports: ["0.0.0.0:3001:3000"]}
  automatismos: {image: nodered/node-red, ports: ["1880:1880"]}
  automatismos-2: {image: nodered/node-red, ports: ["1881:1880"]}
  recetas: {build: ../proyectos/recetas, ports: ["8080:8080"]}
Y
cat > servidor/tuneles.yaml <<'Y'
ingress:
  - {hostname: wiki.ejemplo.net, service: "http://localhost:3000"}
  - {hostname: auto.ejemplo.net, service: "http://localhost:1880"}
  - {hostname: auto-2.ejemplo.net, service: "http://localhost:1881"}
  - {hostname: practicas.ejemplo.net, service: "http://localhost:3001"}
Y
python3 - <<'P'
import datetime as D
h = D.date(2026, 12, 20)
def reg(n, dias, quien):
    open(f"servidor/registros/{n}.log", "w").write("".join(f"{h - D.timedelta(d)} {q} GET / 200\n" for d in dias for q in quien))
reg("wiki", range(0, 60), ["100.64.0.2 (vpn marta)"]); reg("tienda-practicas", range(210, 215), ["192.168.1.20 (casa marta)"]); reg("tienda-practicas-externo", range(0, 9), ["185.220.101.4 (internet) escaneo"])
reg("automatismos", range(0, 60), ["127.0.0.1 (proyectos/avisos)"]); reg("automatismos-2", range(300, 302), ["192.168.1.20 (casa marta)"]); reg("recetas", range(0, 60), ["192.168.1.31 (casa cocina)"])
P
echo 'AVISOS_URL = "http://localhost:1880/webhook/avisos"  # se lanza cada hora' > proyectos/avisos/config.py; echo '# Recetas: tableta de la cocina, solo en casa' > proyectos/recetas/README.md; echo '# Servidor de casa' > README.md
