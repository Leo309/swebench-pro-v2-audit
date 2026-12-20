#!/usr/bin/env python3
"""Runner: apply a patch inside a SWE-bench Pro task image and run the task's
unmodified V2 verifier (tests/test.sh). No LLM involved.

  run_eval.py --task <instance_id> --patch gold|nop|<file.diff> --out <dir>
              [--images v2|v1] [--timeout 3000] [--keep-image]

Writes <out>/result.json with reward (1/0), per-test statuses, failing required
tests, and raw logs next to it.
"""
import argparse, json, os, shutil, subprocess, sys, tempfile, time, ast
from pathlib import Path

ROOT = Path(os.environ.get("SBP_ROOT", "/home/user/dl/SWE-bench_Pro-os"))
TASKS = ROOT / "v2" / "tasks"
V1_JSONL = ROOT / "helper_code" / "sweap_eval_full_v2.jsonl"

def v1_image(iid):
    repo = None
    with open(V1_JSONL) as f:
        for line in f:
            r = json.loads(line)
            if r["instance_id"] == iid:
                repo = r["repo"]; break
    if repo is None:
        raise SystemExit(f"{iid} not in v1 jsonl")
    base, name = repo.lower().split("/")
    h = iid.replace("instance_", "")
    if iid == "instance_element-hq__element-web-ec0f940ef0e8e3b61078f145f34dc40d1938e6c5-vnan":
        name = "element-web"
    elif "element-hq" in repo.lower():
        name = "element"
        if h.endswith("-vnan"): h = h[:-5]
    elif h.endswith("-vnan"):
        h = h[:-5]
    return "jefzda/sweap-images:" + f"{base}.{name}-{h}"[:128]

def image_for(iid, source):
    return f"ghcr.io/scaleapi/swe-bench_pro-v2:{iid}" if source == "v2" else v1_image(iid)

def parse_list(x):
    if isinstance(x, list): return x
    try: return json.loads(x)
    except Exception:
        try: return ast.literal_eval(x)
        except Exception: return []

INNER = r'''
cd /app 2>/dev/null || cd /testbed || exit 97
if [ -s /work/patch.diff ]; then
  (git apply --verbose /work/patch.diff || patch --fuzz=5 -p1 -i /work/patch.diff) > /logs/verifier/apply.log 2>&1 \
    || { echo APPLY_FAILED > /logs/verifier/status.txt; exit 98; }
fi
git diff --stat > /logs/verifier/diffstat.txt 2>&1
bash /tests/test.sh > /logs/verifier/test-sh.log 2>&1
echo "exit=$?" > /logs/verifier/status.txt
chmod -R a+rwX /logs/verifier
'''

def load_env():
    """Pick up env.sh (container proxy / CA bundle) written by setup_env.sh."""
    f = Path(__file__).resolve().parent.parent / "env.sh"
    if f.exists():
        for tok in f.read_text().replace("export", " ").split():
            if "=" in tok:
                k, v = tok.split("=", 1); os.environ.setdefault(k, v)

def main():
    load_env()
    ap = argparse.ArgumentParser()
    ap.add_argument("--task", required=True)
    ap.add_argument("--patch", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--images", default=os.environ.get("SBP_IMAGES", "v2"))  # env read after load_env()
    ap.add_argument("--timeout", type=int, default=3000)
    ap.add_argument("--keep-image", action="store_true")
    a = ap.parse_args()

    tdir = TASKS / a.task
    if not tdir.is_dir(): raise SystemExit(f"no such task {a.task}")
    out = Path(a.out).resolve(); out.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="sbp_"))
    if a.patch == "gold":
        shutil.copy(tdir / "solution" / "gold_patch.diff", work / "patch.diff")
    elif a.patch == "nop":
        (work / "patch.diff").write_text("")
    else:
        shutil.copy(a.patch, work / "patch.diff")
    shutil.copy(work / "patch.diff", out / "patch.diff")
    logs = out / "verifier"; shutil.rmtree(logs, ignore_errors=True); logs.mkdir()
    (work / "inner.sh").write_text(INNER)

    image = image_for(a.task, a.images)
    cmd = ["docker", "run", "--rm", "--entrypoint", "/bin/bash",
           "--cpus", "2", "--memory", "6g",
           "-v", f"{tdir/'tests'}:/tests:ro", "-v", f"{work}:/work:ro", "-v", f"{logs}:/logs/verifier"]
    proxy = os.environ.get("SBP_CONTAINER_PROXY")
    ca = os.environ.get("SBP_CA_BUNDLE")
    if proxy:
        for k in ("HTTPS_PROXY", "https_proxy"): cmd += ["-e", f"{k}={proxy}"]
    if ca:
        cmd += ["-v", f"{ca}:/etc/sbp-ca.crt:ro"]
        for k in ("SSL_CERT_FILE", "NODE_EXTRA_CA_CERTS", "REQUESTS_CA_BUNDLE", "GIT_SSL_CAINFO",
                  "PIP_CERT", "npm_config_cafile", "CURL_CA_BUNDLE"):
            cmd += ["-e", f"{k}=/etc/sbp-ca.crt"]
    cmd += [image, "/work/inner.sh"]
    t0 = time.time()
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=a.timeout)
        rc, err = p.returncode, p.stderr[-2000:]
    except subprocess.TimeoutExpired:
        rc, err = -1, "TIMEOUT"
    dt = time.time() - t0

    cfg = json.load(open(tdir / "tests" / "config.json"))
    f2p, p2p = set(parse_list(cfg.get("fail_to_pass", []))), set(parse_list(cfg.get("pass_to_pass", [])))
    res = {"task": a.task, "patch": a.patch, "image": image, "seconds": round(dt, 1),
           "docker_rc": rc, "docker_err": err, "reward": None}
    st = (logs / "status.txt").read_text().strip() if (logs / "status.txt").exists() else "NO_STATUS"
    res["status"] = st
    rw = logs / "reward.txt"
    if rw.exists(): res["reward"] = int(rw.read_text().strip() or 0)
    oj = logs / "output.json"
    if oj.exists():
        tests = {t.get("name", ""): t.get("status") for t in json.load(open(oj)).get("tests", [])}
        passed = {n for n, s in tests.items() if s == "PASSED"}
        res["n_tests_reported"] = len(tests)
        res["f2p_total"], res["p2p_total"] = len(f2p), len(p2p)
        res["f2p_failed"] = sorted(f2p - passed)
        res["p2p_failed"] = sorted(p2p - passed)
        res["failed_status"] = {n: tests.get(n, "MISSING") for n in sorted((f2p | p2p) - passed)}
    json.dump(res, open(out / "result.json", "w"), indent=1)
    shutil.rmtree(work, ignore_errors=True)
    if not a.keep_image:
        subprocess.run(["docker", "rmi", "-f", image], capture_output=True)
    print(json.dumps({k: res.get(k) for k in ("task", "patch", "reward", "status", "seconds")} |
                     {"f2p_failed": len(res.get("f2p_failed", [])), "p2p_failed": len(res.get("p2p_failed", []))}))

if __name__ == "__main__":
    main()
