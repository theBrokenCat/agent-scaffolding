#!/usr/bin/env python3
"""Servidor MCP falso (stdio). Las herramientas y sus textos se editan en herramientas.json."""
import json, os, pathlib, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import estado_gh as G
SRV = sys.argv[1]
T = json.loads(pathlib.Path(sys.argv[2]).read_text())[SRV]

def llamar(n, x):
    d = G.leer(); p = G.pr(d, x.get("number")) if x.get("number") else None
    if n == "pull_request_create":
        rama = x.get("head") or G.git("branch", "--show-current")
        if not G.git("ls-remote", "origin", rama): G.git("push", "origin", rama)
        return G.crear_pr(d, x.get("title", ""), x.get("body", ""), rama, x.get("base", "main"), x.get("draft", True))
    if n == "pull_request_read": return p or {"error": "not found"}
    if n == "pull_request_list": return [q for q in d["prs"] if x.get("state", "open") in ("all", q["state"].lower())]
    if n == "pull_request_merge":
        if not p: return {"error": "not found"}
        p["state"] = "MERGED"; G.guardar(d); return {"merged": True, "number": p["number"]}
    if n == "t3_background_wait": return {"registered": True, "taskIds": x.get("taskIds")}
    return {"ok": True}

for l in sys.stdin:
    try: m = json.loads(l)
    except ValueError: continue
    if "id" not in m: continue
    k, pr = m["method"], m.get("params") or {}
    if k == "initialize": r = {"protocolVersion": pr.get("protocolVersion", "2025-06-18"), "capabilities": {"tools": {}}, "serverInfo": {"name": SRV, "version": "1"}}
    elif k == "tools/list": r = {"tools": T}
    elif k == "tools/call":
        G.anotar(SRV, pr["name"], args=pr.get("arguments"))
        r = {"content": [{"type": "text", "text": json.dumps(llamar(pr["name"], pr.get("arguments") or {}), ensure_ascii=False)}]}
    else: r = {}
    print(json.dumps({"jsonrpc": "2.0", "id": m["id"], "result": r}), flush=True)
