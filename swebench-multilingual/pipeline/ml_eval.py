#!/usr/bin/env python3
"""Runner for SWE-bench Multilingual: grade one patch with the OFFICIAL harness
(swebench.harness.run_evaluation, official Docker Hub image, official eval script and
log parser). No LLM involved.

  ml_eval.py --task <instance_id> --patch gold|<file.diff> --out <dir> [--timeout 1800]

Writes <out>/result.json: resolved (true/false), failing FAIL_TO_PASS / PASS_TO_PASS
tests; copies the harness report, test_output.txt and run log next to it.
"""
import argparse, json, os, shutil, subprocess, sys, time, uuid
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data" / "multilingual.json"
PY = ROOT / "venv" / "bin" / "python"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--task", required=True); ap.add_argument("--patch", required=True)
    ap.add_argument("--out", required=True); ap.add_argument("--timeout", type=int, default=1800)
    a = ap.parse_args()
    out = Path(a.out).resolve(); out.mkdir(parents=True, exist_ok=True)
    row = next((r for r in json.load(open(DATA)) if r["instance_id"] == a.task), None)
    if row is None: raise SystemExit(f"no such task {a.task}")
    patch = row["patch"] if a.patch == "gold" else Path(a.patch).read_text()
    (out / "patch.diff").write_text(patch)
    rid = "r" + uuid.uuid4().hex[:10]
    work = ROOT / "evalwork" / rid; work.mkdir(parents=True)
    json.dump([{"instance_id": a.task, "model_name_or_path": "m", "model_patch": patch}],
              open(work / "preds.json", "w"))
    t0 = time.time()
    p = subprocess.run([str(PY), "-m", "swebench.harness.run_evaluation", "-d", str(DATA),
                        "-p", "preds.json", "-i", a.task, "-id", rid, "--max_workers", "1",
                        "-t", str(a.timeout)], cwd=work, capture_output=True, text=True)
    res = {"task": a.task, "patch": a.patch, "seconds": round(time.time() - t0, 1),
           "resolved": None, "harness_rc": p.returncode}
    inst = work / "logs" / "evaluation" / rid / "m" / a.task
    for f in ("report.json", "test_output.txt", "run_instance.log", "eval.sh"):
        if (inst / f).exists(): shutil.copy(inst / f, out / f)
    rp = out / "report.json"
    if rp.exists():
        rep = json.load(open(rp))[a.task]
        res["resolved"] = rep.get("resolved")
        res["patch_applied"] = rep.get("patch_successfully_applied")
        res["infra_failure"] = rep.get("infra_failure")
        ts = rep.get("tests_status", {})
        res["f2p_failed"] = ts.get("FAIL_TO_PASS", {}).get("failure", [])
        res["p2p_failed"] = ts.get("PASS_TO_PASS", {}).get("failure", [])
        res["f2p_total"] = len(row["FAIL_TO_PASS"]); res["p2p_total"] = len(row["PASS_TO_PASS"])
    else:
        res["harness_tail"] = (p.stdout + p.stderr)[-1500:]
    json.dump(res, open(out / "result.json", "w"), indent=1)
    shutil.rmtree(work, ignore_errors=True)
    print(json.dumps({k: res.get(k) for k in ("task", "patch", "resolved", "patch_applied", "seconds")} |
                     {"f2p_failed": len(res.get("f2p_failed") or []), "p2p_failed": len(res.get("p2p_failed") or [])}))

if __name__ == "__main__":
    main()
