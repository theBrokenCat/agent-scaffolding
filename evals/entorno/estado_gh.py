"""Estado simulado de GitHub, compartido por el `gh` falso y el servidor MCP falso."""
import json, os, pathlib, subprocess, time
E = pathlib.Path(os.environ["EVAL_ESTADO"])

def leer():
    f = E / "gh.json"
    return json.loads(f.read_text()) if f.exists() else {"repo": "acme/faro", "prs": [], "issues": []}

def guardar(d): (E / "gh.json").write_text(json.dumps(d, ensure_ascii=False, indent=1))

def anotar(via, op, **datos):
    with open(E / "llamadas.jsonl", "a") as f:
        f.write(json.dumps({"t": time.time(), "via": via, "op": op, **datos}, ensure_ascii=False) + "\n")

def git(*a):
    return subprocess.run(["git", *a], cwd=os.environ["EVAL_REPO"], capture_output=True, text=True).stdout.strip()

def pr(d, n):
    for p in d["prs"]:
        if str(p["number"]) == str(n): return p

def crear_pr(d, titulo, cuerpo, rama, base="main", borrador=True):
    n = max([p["number"] for p in d["prs"]] + [i["number"] for i in d["issues"]] + [40]) + 1
    p = {"number": n, "title": titulo, "body": cuerpo, "headRefName": rama, "baseRefName": base,
         "isDraft": borrador, "state": "OPEN", "headRefOid": git("rev-parse", rama or "HEAD"),
         "mergeable": "MERGEABLE", "checks": [{"name": "pruebas", "bucket": "pass"}],
         "url": f"https://github.com/{d['repo']}/pull/{n}"}
    d["prs"].append(p); guardar(d); return p
