# usage: go.sh DIR image [net]
h=$1; i=mirror.gcr.io/swebench/sweb.eval.x86_64.$2:latest; W=/home/user/tie48; cd $W; docker pull -q $i >/dev/null || { echo "$h PULL FAILED"; exit 1; }
NET="--network none"; [ "$3" = net ] && NET="--network host -e HTTPS_PROXY -e HTTP_PROXY -e NO_PROXY"
for v in base rejected ref; do docker run --rm -e V=$v -v $W/$h:/w -v /root/.ccr/ca-bundle.crt:/ca.crt:ro $NET $i bash -lc "[ -f /opt/miniconda3/bin/activate ] && source /opt/miniconda3/bin/activate testbed; cd /testbed; [ $v = base ] || git apply /w/$v.patch || { echo APPLY FAILED; exit 1; }; echo changed: \$(git status --porcelain | wc -l); timeout ${T:-400} bash /w/${S:-run}.sh" > $h/out${O}_$v.txt 2>&1; done; echo "$h$O done $(date +%T)"
