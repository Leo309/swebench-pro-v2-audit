#!/usr/bin/env python3
"""Dump SWE-bench Multilingual rows (data/multilingual.json) into tasks/<id>/ files
that the model roles can read: problem_statement.md (ALL the solver sees), gold.patch,
test.patch, meta.json (FAIL_TO_PASS, PASS_TO_PASS, repo, image, eval_script)."""
import json, sys
from pathlib import Path
root = Path(__file__).resolve().parent.parent
rows = json.load(open(root / "data" / "multilingual.json"))
for r in rows:
    d = root / "tasks" / r["instance_id"]; d.mkdir(parents=True, exist_ok=True)
    (d / "problem_statement.md").write_text(r["problem_statement"])
    (d / "gold.patch").write_text(r["patch"])
    (d / "test.patch").write_text(r["test_patch"])
    (d / "eval.sh").write_text(r["eval_script"])
    json.dump({k: r[k] for k in ("instance_id", "repo", "base_commit", "created_at", "image",
              "log_parser", "eval_type", "FAIL_TO_PASS", "PASS_TO_PASS")}, open(d / "meta.json", "w"), indent=1)
print(len(rows), "tasks written")
