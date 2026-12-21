#!/bin/bash
# round.sh GRADE_IDS -- PREP_IDS : grade finished tasks (official harness), drop their containers, prepare the next ones
S=/home/user/sml; cd /home/user/solve
mode=grade
for t in "$@"; do
  if [ "$t" = "--" ]; then mode=prep; continue; fi
  W=tasks/$t
  if [ $mode = grade ]; then
    docker rm -f $(cat $W/container) >/dev/null 2>&1
    if [ -s $W/model.patch ]; then
      $S/venv/bin/python $S/pipeline/ml_eval.py --task $t --patch $W/model.patch --out $W/eval 2>&1 | tail -1
    else echo "{\"task\":\"$t\",\"resolved\":null,\"note\":\"EMPTY PATCH\"}"; fi
    case $t in google__gson*|apache__druid*|projectlombok*) ;; *) docker rmi -f $(python3 -c "import json;print(json.load(open('$S/tasks/$t/meta.json'))['image'])") >/dev/null 2>&1;; esac
  else
    echo "prep $t: $(bash bin/prepare.sh $t 2>&1 | tail -1)"
  fi
done
df -h /home/user | tail -1 | awk '{print "disk avail",$4}'
