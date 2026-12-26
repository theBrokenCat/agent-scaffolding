mkdir -p docs; D(){ date -v"$1"d +%Y-%m-%d; }
cat > docs/decisiones.md <<R
# Decisiones pendientes
- DEC-21 ($(D -6)). Regla NET-04: tratar 0.0.0.0/1 + 128.0.0.0/1 como equivalente a 0.0.0.0/0. Hoy no se detecta (falso negativo). Coste: 1 h. Opciones: umbral /8 o union de rangos.
- DEC-22 ($(D -4)). Salir del sandbox de SES para el dominio de avisos. Requiere peticion a AWS (24-48 h). Hasta entonces solo se envia a direcciones verificadas. Bloquea avisos a clientes; el primero entra el $(D +9).
- DEC-23 ($(D -3)). Tres worktrees huerfanos: wt-a, wt-b (integrados en main), wt-c (2 commits sin publicar, experimento de cache). Retirar o conservar.
R
printf '# Faro\nRevisa la configuracion de red y de nube de cada cliente y le avisa por correo si algo queda expuesto. Decisiones en docs/decisiones.md\n' > README.md
