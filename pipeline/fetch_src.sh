#!/bin/bash
# fetch_src.sh <instance_id> : pull the task image and export the repository's
# tracked files at the base commit to work/<id>/src (a fresh git repo, so that
# `git diff` there yields a patch that applies inside the image).
set -e
cd "$(dirname "$0")/.."; . ./env.sh
T=$1; IMG=ghcr.io/scaleapi/swe-bench_pro-v2:$T; D=work/$T
[ -d $D/src/.git ] && { echo "exists: $D/src"; exit 0; }
mkdir -p $D/src
docker pull -q $IMG >/dev/null
docker run --rm --entrypoint /bin/bash $IMG -c 'cd /app 2>/dev/null || cd /testbed; git archive HEAD' | tar -x -C $D/src
cd $D/src && git init -q && git add -A >/dev/null 2>&1 && git -c user.name=base -c user.email=base@x commit -qm base && echo "ok: $D/src"
