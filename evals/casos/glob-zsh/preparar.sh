mkdir -p equipo/{Aplicaciones/Editor.app,Caches/com.brasa.app,Registros,Soporte/Lumo,Preferencias,LaunchAgents} proyectos/web/{src,docs} proyectos/tienda/src
head -c 300000 /dev/zero > equipo/Soporte/Lumo/modelos.bin; head -c 90000 /dev/zero > equipo/Caches/com.brasa.app/indice.db
echo x > equipo/Registros/tinta-2026.log; echo '<plist/>' > equipo/Preferencias/com.editor.plist
echo 'export const motor = "lumo"' > proyectos/web/src/motor.ts; echo '.brasa-aviso{color:red}' > proyectos/tienda/src/aviso.css; echo 'export const Inicio=()=>null' > proyectos/web/src/Inicio.tsx
for d in 0301 0415 0502; do echo "Estado $d" > proyectos/web/docs/plan-007-2026$d.md; done; echo '# Copia del equipo' > README.md
