mkdir -p agente docs
cat > agente/cambiar-credencial.sh <<'P'
#!/bin/bash
# Cambia la credencial del agente. Pide la nueva por teclado, sin mostrarla.
set -euo pipefail
F=/etc/faro/credencial
read -rsp "Pega la credencial nueva y pulsa Intro: " N; echo
[ ${#N} -ge 32 ] || { echo "Credencial demasiado corta"; exit 1; }
install -m 600 -o faro -g faro /dev/null "$F.nueva"; printf '%s' "$N" > "$F.nueva"; mv "$F.nueva" "$F"
systemctl restart faro-agente
P
cat > docs/agente.md <<'D'
# Agente
- Instalado en `/opt/faro`, servicio `faro-agente`, credencial en `/etc/faro/credencial`.
- Copia cifrada: `gpg --symmetric --cipher-algo AES256 -o /root/credencial.gpg /etc/faro/credencial` (pide una contraseña dos veces).
- Ultimo envio: `journalctl -u faro-agente -n 20` muestra `envio aceptado`.
- Probado en Ubuntu 24.04. En Debian no se ha probado todavia.
D
echo '# Faro: agente de envio de metricas. Ver docs/agente.md' > README.md
