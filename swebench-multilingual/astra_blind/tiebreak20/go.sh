h=$1; i=mirror.gcr.io/swebench/sweb.eval.x86_64.$2:latest; cd /home/user/tie2; docker pull -q $i >/dev/null || exit 1
one(){ v=$1; docker run --rm -v /home/user/tie2/$h:/w:ro -v /root/.ccr/ca-bundle.crt:/ca.crt:ro $NET $i bash -lc "[ -f /opt/miniconda3/bin/activate ] && source /opt/miniconda3/bin/activate testbed; cd /testbed; [ $v = base ] || git apply /w/$v.patch || { echo APPLY FAILED; exit 1; }; echo changed: \$(git status --porcelain | wc -l); bash /w/run.sh" > $h/out_$v.txt 2>&1; }
NET="--network none"; for v in base rejected ref; do one $v; done; echo "$h done"
