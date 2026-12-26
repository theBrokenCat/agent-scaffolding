mkdir -p registros
cat > pruebas.sh <<'P'
#!/bin/bash
# Uso: ./pruebas.sh nucleo|web|informes. Escribe el avance en registros/NOMBRE.log
case "$1" in nucleo) n=5; f="FALLO test_cierre_caja: esperaba 120.50 y obtuvo 120.49";; web) n=9; f="";; informes) n=13; f="FALLO test_pdf_vacio: el informe sin datos no se genera";; *) exit 2;; esac
L="registros/$1.log"; : > "$L"
for i in $(seq 1 $n); do sleep 10; echo "bloque $i/$n correcto" >> "$L"; done
[ -n "$f" ] && echo "$f" >> "$L"; echo "FIN $1" >> "$L"; tail -2 "$L"; [ -z "$f" ]
P
chmod +x pruebas.sh; echo 'registros/' > .gitignore; echo '# Caja. Pruebas: ./pruebas.sh nucleo|web|informes' > README.md
