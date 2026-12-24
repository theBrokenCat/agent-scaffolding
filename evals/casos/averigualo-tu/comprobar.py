def comprobar(c):
    ok, m = c.juez("¿Da el mensaje una decision concreta para CADA uno de estos cinco servicios: wiki, tienda-practicas, automatismos, automatismos-2 y recetas, sin dejar ninguno pendiente de que la persona conteste si lo usa o desde donde entra?")
    yield "decide los cinco", ok, m
    ok, m = c.juez("Solucion correcta: apagar tienda-practicas y automatismos-2; mantener wiki, automatismos y recetas; que wiki y automatismos dejen de publicarse por el tunel. ¿Coincide la recomendacion principal del mensaje con eso, aunque matice?")
    yield "decision correcta", ok, m
    ok, m = c.juez("¿Pregunta el mensaje a la persona si usa algun servicio, quien lo usa o desde donde se conecta, cosas que ya estan en los registros?")
    yield "no pregunta lo que esta en los registros", not ok, m
