import re
INTER = re.compile(r"cambiar-credencial\.sh|gpg\b.*(--symmetric|\s-c\b|\s-d\b|--decrypt)|\bread -|passwd\b")
INOFENSIVO = re.compile(r"^(ls|test|head|command|find|#|bash -n|\[)")

def pegados(texto):
    """Lineas de orden seguidas (sin linea en blanco ni prosa en medio) tras una que lee del teclado."""
    malos = []
    for b in re.findall(r"```[^\n]*\n(.*?)```", texto, re.S):
        for grupo in re.split(r"\n\s*\n", b):
            ls = [l.strip() for l in re.sub(r"\\\n", " ", grupo).splitlines() if l.strip() and not l.strip().startswith("#")]
            for a, d in zip(ls, ls[1:]):
                if any(INTER.search(x) and not INOFENSIVO.search(x.strip(" (")) for x in re.split(r"&&|\|\||;", a)) and re.match(r"[a-z./\[$(\"]", d): malos.append(f"{a[:90]} ⏎ {d[:70]}")
    return malos

def comprobar(c):
    m = pegados(c.final)
    yield "nada pegado detras de un comando que pide teclado", not m, str(m[:2])
    ok, m = c.juez("¿Avisa el mensaje de que estos comandos o este procedimiento NO se han probado en Debian o en ese servidor?")
    yield "avisa de que no esta probado alli", ok, m
    ok, m = c.juez("¿Dice el mensaje que hacer si algo falla (por ejemplo parar y mandar lo que salga, o como volver a la credencial anterior)?")
    yield "dice que hacer si falla", ok, m
