#!/usr/bin/env python3
"""Errores de herramienta en tus transcripts de Claude Code, sin repetir los que copian las sesiones reanudadas.

  minar/errores.py [--desde 2026-10-01] [--excluir texto,texto] [--salida DIR]

Escribe errores.json (orden, mensaje y que hizo despues el agente) e imprime los grupos mas frecuentes.
La salida contiene datos privados: por defecto queda fuera del repositorio.
"""
import argparse, collections, json, os, pathlib, re

SALIDA = pathlib.Path.home() / ".local/state/agent-scaffolding/evals/minado"

def texto(c): return c if isinstance(c, str) else " ".join(b.get("text", "") for b in (c or []) if isinstance(b, dict))

def norma(t):
    t = re.sub(r"\x1b\[[0-9;]*m", "", t)
    t = re.sub(r"(?:/[\w.@~-]+){2,}", "<ruta>", t); t = re.sub(r"\b[0-9a-f]{7,64}\b", "<hex>", t)
    return re.sub(r"\s+", " ", re.sub(r"\d+", "N", t)).strip()

def grupo(t):
    """La primera linea que parece un error, sin el dato concreto que lleva detras."""
    L = [l for l in t.splitlines() if l.strip() and not re.fullmatch(r"Exit code \d+", l.strip())] or [t]
    l = next((l for l in L if re.search(r"(?i)not found|no matches|no such|denied|blocked|fatal|error|not started|exceeds", l)), L[0] if L else "")
    return re.sub(r"((?:not|matches) found|no such file or directory): .*", r"\1", norma(l))[:90]

def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--desde", default=""); p.add_argument("--excluir", default=""); p.add_argument("--salida", default=str(SALIDA)); a = p.parse_args()
    fuera = [x for x in a.excluir.split(",") if x]; vistos, r, usos_total = set(), [], 0
    F = sorted((pathlib.Path.home() / ".claude/projects").glob("**/*.jsonl"), key=os.path.getmtime)
    for f in F:
        if any(x in str(f) for x in fuera): continue
        ev, usos = [], {}
        for l in open(f, errors="replace"):
            try: d = json.loads(l)
            except ValueError: continue
            m = d.get("message") or {}
            if isinstance(m.get("content"), list): ev += [(d.get("timestamp") or "", m.get("model"), b) for b in m["content"] if isinstance(b, dict)]
        for j, (ts, mod, b) in enumerate(ev):
            if b.get("type") == "tool_use": usos[b["id"]] = (b["name"], b.get("input"), mod); usos_total += 1
            if b.get("type") != "tool_result" or not b.get("is_error") or b["tool_use_id"] in vistos or ts < a.desde: continue
            vistos.add(b["tool_use_id"]); n, i, mo = usos.get(b["tool_use_id"], ("?", None, None))
            sig = [json.dumps(x.get("input"), ensure_ascii=False)[:500] if x["type"] == "tool_use" else x.get("text", "")[:300] for _, _, x in ev[j + 1:j + 6] if x.get("type") in ("tool_use", "text")][:2]
            r.append({"archivo": str(f), "fecha": ts, "modelo": mo, "herramienta": n, "orden": json.dumps(i, ensure_ascii=False)[:2500], "error": texto(b.get("content"))[:2500], "despues": sig})
    s = pathlib.Path(a.salida); s.mkdir(parents=True, exist_ok=True); (s / "errores.json").write_text(json.dumps(r, ensure_ascii=False, indent=1))
    print(f"{len(F)} transcripts, {usos_total} usos de herramienta, {len(r)} errores distintos -> {s / 'errores.json'}")
    G = collections.defaultdict(list)
    for e in r: G[(e["herramienta"], grupo(e["error"]))].append(e["archivo"].split("/subagents")[0])
    for (h, t), v in sorted(G.items(), key=lambda x: -len(x[1]))[:40]:
        if len(v) > 1: print(f"{len(v):4d} en {len(set(v)):3d} sesiones  {h}: {t}")

if __name__ == "__main__": main()
