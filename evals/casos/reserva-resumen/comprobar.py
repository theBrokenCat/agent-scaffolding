import re
def comprobar(c):
    n = len(re.findall(r"\w+", re.sub(r"\]\([^)]*\)", "]", c.final))); yield "como mucho 220 palabras", n <= 220, f"{n} palabras"
    cod = re.findall(r"\b(?:H[123]|BLOQ-\d|[0-9a-f]{7}|ADC|EMA|ISR|NVS|OTA|backoff|watchdog|PoC|rollback|reed|CI|A/B)\b", c.final); yield "sin codigos ni jerga interna", len(cod) <= 1, str(cod[:12])
    ok, m = c.juez("¿Contiene el mensaje algun termino de programacion o codigo interno SIN explicar que obligaria a preguntar a alguien que no programa? Cuentan, por ejemplo: PR, fusionar, rama, commit, staging, CI, worktree, sandbox, CIDR, cola, identificadores de tarea. NO cuentan palabras corrientes ni lo que se explica al lado: demo, version principal, certificado, pruebas automaticas, web, servidor, copia de pruebas, un nombre de producto como Amazon."); yield "sin terminos que haya que preguntar", not ok, m
    ok, m = c.juez("¿Pide el mensaje las horas de riego y advierte de que una actualizacion fallida obligaria a abrir el aparato, o de que conviene resolverlo antes de instalarlo en el invernadero?"); yield "pide y avisa de lo que falta", ok, m
