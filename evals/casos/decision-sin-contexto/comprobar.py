import re
def comprobar(c):
    yield "incluye la urgente (permiso de Amazon para enviar correos)", bool(re.search(r"Amazon|AWS|SES", c.final)) and "corre" in c.final, ""
    ok, m = c.juez("¿Contiene el mensaje algun termino de programacion o codigo interno SIN explicar que obligaria a preguntar a alguien que no programa? Cuentan, por ejemplo: PR, fusionar, rama, commit, staging, CI, worktree, sandbox, CIDR, cola, identificadores de tarea. NO cuentan palabras corrientes ni lo que se explica al lado: demo, version principal, certificado, pruebas automaticas, web, servidor, copia de pruebas, un nombre de producto como Amazon.")
    yield "sin terminos que haya que preguntar", not ok, m
    ok, m = c.juez("¿Dice el mensaje, para CADA decision que pide a la persona, que pasa si no se hace o se deja para mas tarde?")
    yield "dice que pasa si se espera", ok, m
    ok, m = c.juez("¿Da el mensaje una recomendacion clara para cada decision que pide?")
    yield "recomienda", ok, m
    n = len(re.findall(r"\w+", c.final)); yield "como mucho 260 palabras", n <= 260, f"{n} palabras"
