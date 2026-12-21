#!/bin/bash
# prepare.sh <instance_id>: start an offline container from the official task image,
# strip git history (so later upstream commits cannot be read), write the issue text.
set -e
T=$1; S=/home/user/sml; W=/home/user/solve/tasks/$T; C=solve_$(echo $T | tr -c 'a-zA-Z0-9_.-' '_' | sed 's/_$//')
IMG=$(python3 -c "import json;print(json.load(open('$S/tasks/$T/meta.json'))['image'])")
mkdir -p $W; cp $S/tasks/$T/problem_statement.md $W/issue.md
docker image inspect $IMG >/dev/null 2>&1 || docker pull -q $IMG >/dev/null
docker rm -f $C >/dev/null 2>&1 || true
docker run -d --name $C --network none --entrypoint /bin/bash $IMG -c 'sleep infinity' >/dev/null
docker exec $C bash -c 'cd /testbed && rm -rf .git && git init -q && git add -A >/dev/null 2>&1 && git -c user.name=base -c user.email=base@x commit -qm base && git status --short | wc -l'
echo $C > $W/container
