#!/usr/bin/env python3
"""Regenera sistema.md con el texto que T3 Code anade al prompt de sistema, tomado de tu transcript mas reciente."""
import json, os, pathlib, sys
P = pathlib.Path.home() / ".claude/projects"
for f in sorted(P.glob("*/*.jsonl"), key=os.path.getmtime, reverse=True):
    for l in reversed(f.read_text(errors="replace").splitlines()):
        if '"prompt_snapshot"' not in l or "<runtime_info>" not in l: continue
        for s in (json.loads(l).get("attachment") or {}).get("systemPrompt", []):
            t = s if isinstance(s, str) else s.get("text", "")
            if t.startswith("<runtime_info>"):
                (pathlib.Path(__file__).parent / "sistema.md").write_text(t); print(f"{len(t)} caracteres desde {f.name}"); sys.exit()
sys.exit("no hay ningun prompt de T3 en el historial")
