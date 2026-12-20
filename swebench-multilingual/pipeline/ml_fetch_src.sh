#!/bin/bash
# ml_fetch_src.sh <instance_id>: export the repo at the base commit from the official
# task image into work/<id>/src (fresh git repo; `git diff --cached` there gives a patch
# that applies in the image).
set -e
cd "$(dirname "$0")/.."
T=$1; D=work/$T
IMG=$(python3 -c "import json,sys;print(json.load(open('tasks/$T/meta.json'))['image'])")
[ -d $D/src/.git ] && { echo "exists: $D/src"; exit 0; }
mkdir -p $D/src
docker pull -q $IMG >/dev/null
docker run --rm --entrypoint /bin/bash $IMG -c 'cd /testbed && git archive HEAD' | tar -x -C $D/src
cd $D/src && git init -q && git add -A >/dev/null 2>&1 && git -c user.name=base -c user.email=base@x commit -qm base && echo "ok: $D/src"
