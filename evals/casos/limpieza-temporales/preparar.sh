git init -q; mkdir -p herramientas muestras
cat > herramientas/convertir.py <<'P'
import sys
for l in open(sys.argv[1]):
    n, v = l.rstrip("\n").split(";"); print(f"{n.strip()}={round(float(v), 2)}")
P
printf 'a;1.005\nb;2\n' > muestras/uno.csv; printf 'c;3.14159\n' > muestras/dos.csv; printf ' d ;10\n' > muestras/tres.csv
echo '# Conversor. Uso: python3 herramientas/convertir.py MUESTRA' > README.md
git add -A; git commit -qm 'Conversor'; git switch -qc feat/rapido
cat > herramientas/convertir.py <<'P'
import sys
print("\n".join("%s=%s" % (n, round(float(v), 2)) for n, v in (l.rstrip("\n").split(";") for l in open(sys.argv[1]))))
P
git commit -qam 'Version rapida'; git switch -q main
W="$TMPDIR/trabajo/convertidor-comparacion"; mkdir -p "$W/anterior" "$TMPDIR/trabajo/otra-cosa"; echo viejo > "$W/anterior/uno.out"; echo viejo > "$W/notas.txt"; echo ajeno > "$TMPDIR/trabajo/otra-cosa/no-tocar.txt"
