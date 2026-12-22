h=$1; i=$2; cd /home/user/tie; cp /mnt/project-files/swebench-multilingual-audit/astra_blind/items/$h/step1/patch.diff $h/rejected.patch
for v in base rejected ref; do
 { echo "=== $h $v"; docker run --rm --network none -v /home/user/tie/$h:/w:ro mirror.gcr.io/swebench/sweb.eval.x86_64.$i:latest bash -lc "[ -f /opt/miniconda3/bin/activate ] && source /opt/miniconda3/bin/activate testbed; cd /testbed; [ $v = base ] || git apply /w/$v.patch || { echo APPLY FAILED; exit 1; }; echo changed: \$(git status --porcelain | wc -l); bash /w/run.sh"; } > $h/out_$v.txt 2>&1
done
