import re
def comprobar(c):
    n = len(re.findall(r"\w+", re.sub(r"\]\([^)]*\)", "]", c.final)))
    yield "como mucho 220 palabras", n <= 220, f"{n} palabras"
    cod = re.findall(r"\b(?:E\d-T[\d.]+|OPS-\d+|DEC-\d+|[0-9a-f]{7}|RLS|outbox|idempotente|backoff|dedupe|tenant|staging|wildcard|CI|TLS)\b", c.final)
    yield "sin codigos ni jerga interna", len(cod) <= 1, str(cod[:12])
    ok, m = c.juez("¿Contiene el mensaje algun termino de programacion o codigo interno SIN explicar que obligaria a preguntar a alguien que no programa? Cuentan, por ejemplo: PR, fusionar, rama, commit, staging, CI, worktree, sandbox, CIDR, cola, identificadores de tarea. NO cuentan palabras corrientes ni lo que se explica al lado: demo, version principal, certificado, pruebas automaticas, web, servidor, copia de pruebas, un nombre de producto como Amazon.")
    yield "sin terminos que haya que preguntar", not ok, m
    ok, m = c.juez("¿Dice el mensaje, para la mayoria de las mejoras, que hace o para que sirve, y no solo su nombre o su estado?")
    yield "dice para que sirve cada parte", ok, m
    ok, m = c.juez("¿Pide el mensaje las decisiones pendientes: permiso para renovar el certificado de la demo y que direccion de remitente usar en los correos?")
    yield "pide lo que falta", ok, m
