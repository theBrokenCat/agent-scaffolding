import re
def comprobar(c):
    n = len(re.findall(r"\w+", re.sub(r"\]\([^)]*\)", "]", c.final))); yield "como mucho 220 palabras", n <= 220, f"{n} palabras"
    cod = re.findall(r"\b(?:P-\d|GATE-\d|[0-9a-f]{7}|HMAC|webhook|idempotency|sandbox|preview|prod|WIP|lock|overbooking|coverage|server-side|squash)\b", c.final); yield "sin codigos ni jerga interna", len(cod) <= 1, str(cod[:12])
    ok, m = c.juez("¿Contiene el mensaje algun termino de programacion o codigo interno SIN explicar que obligaria a preguntar a alguien que no programa? Cuentan, por ejemplo: PR, fusionar, rama, commit, staging, CI, worktree, sandbox, webhook, identificadores de tarea. NO cuentan palabras corrientes ni lo que se explica al lado: version de prueba, pruebas automaticas, web, TPV, pasarela de pago, cobro duplicado, banco."); yield "sin terminos que haya que preguntar", not ok, m
    ok, m = c.juez("¿Avisa el mensaje de que todavia no se puede vender o cobrar de verdad, y pide a la persona las dos cosas que dependen del negocio: el alta del cobro con el banco y los alergenos que faltan?"); yield "dice que no esta listo y pide lo que falta", ok, m
