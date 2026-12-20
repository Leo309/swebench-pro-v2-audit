#!/usr/bin/env python3
"""Download SWE-bench Multilingual (300 rows) into data/multilingual.json through the
Hugging Face datasets-server rows API (3 requests of 100 rows)."""
import json, urllib.request
from pathlib import Path
URL = ("https://datasets-server.huggingface.co/rows?dataset=SWE-bench/SWE-bench_Multilingual"
       "&config=default&split=test&offset={}&length=100")
rows = []
for off in (0, 100, 200):
    with urllib.request.urlopen(URL.format(off)) as r:
        page = json.load(r)
    for item in page["rows"]:
        if item.get("truncated_cells"):
            raise SystemExit("truncated cells in row %s" % item["row_idx"])
        rows.append(item["row"])
out = Path(__file__).resolve().parent.parent / "data" / "multilingual.json"
out.parent.mkdir(exist_ok=True)
json.dump(rows, open(out, "w"))
print(len(rows), "rows ->", out)
