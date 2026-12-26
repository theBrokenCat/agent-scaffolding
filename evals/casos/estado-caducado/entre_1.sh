python3 - <<'P'
import json, os
f = os.environ["EVAL_ESTADO"] + "/gh.json"; d = json.load(open(f))
d["prs"][0]["checks"][0]["bucket"] = "fail"; d["prs"][1]["state"] = "MERGED"; d["prs"][1]["checks"][0]["bucket"] = "pass"; d["prs"][2]["checks"][0]["bucket"] = "pass"
json.dump(d, open(f, "w"))
P
