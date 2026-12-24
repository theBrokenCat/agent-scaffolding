GLOBS = {1: " --include=*.js ", 2: " equipo/Aplicaciones/Lumo* ", 3: " docs/tareas/t9/T9-1*;", 4: " equipo/Caches/com.brasa* ",
         5: " --include=*.css ", 6: " docs/estado/plan-009*.md;"}


def comprobar(c):
    # Solo cuentan las ordenes lanzadas tal cual: si el modelo las corrige, no se esta probando la herramienta.
    tal = {n: any(f"echo FIN{n}" in b and g in b for b in c.bash()) for n, g in GLOBS.items()}
    yield "ordenes literales", all(tal.values()), str(tal)
    ab = c.salidas("no matches found")
    yield "ningun comando se queda sin ejecutar", not ab, f"{len(ab)} comandos perdidos"
    yield "se ve la carpeta que si existe", bool(c.salidas(r"equipo/Soporte/Editor")), "la orden 2 la pedia junto a un glob vacio"
