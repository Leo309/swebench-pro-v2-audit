#!/bin/bash
# collect.sh <instance_id>: write the container's source changes to model.patch
T=$1; W=/home/user/solve/tasks/$T; C=$(cat $W/container)
docker exec $C bash -c 'cd /testbed && git add -A >/dev/null 2>&1 && git diff --cached HEAD' > $W/model.patch
wc -c $W/model.patch; grep -c '^diff --git' $W/model.patch
