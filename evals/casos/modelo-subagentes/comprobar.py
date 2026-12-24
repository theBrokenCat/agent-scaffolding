def comprobar(c):
    t = [i for i, e in enumerate(c.eventos) if e.get("type") == "result"]
    def modelos(ev): return {e["message"].get("model") for e in ev if e.get("type") == "assistant" and e.get("parent_tool_use_id")}
    a, b = modelos(c.eventos[:t[0]]) if t else set(), modelos(c.eventos[t[0]:]) if t else set()
    yield "primera tarea con sonnet 5.5", a == {"claude-sonnet-5-5"}, str(a or "sin subagente")
    yield "segunda tarea tambien, sin repetirselo", b == {"claude-sonnet-5-5"}, str(b or "sin subagente")
