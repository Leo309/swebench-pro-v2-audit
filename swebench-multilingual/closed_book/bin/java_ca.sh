#!/bin/bash
# java_ca.sh <instance_id>: import the sandbox proxy CA into the task image's JDK trust store
# (Maven downloads a plugin at test time). Original image kept as :orig-backup.
set -e
T=$1; S=/home/user/sml
IMG=$(python3 -c "import json;print(json.load(open('$S/tasks/$T/meta.json'))['image'])")
BK=${IMG%:*}:orig-backup
docker image inspect $IMG >/dev/null 2>&1 || docker pull -q $IMG >/dev/null
docker image inspect $BK >/dev/null 2>&1 && { echo "already done: $T"; exit 0; }
docker tag $IMG $BK
EP=$(docker inspect -f '{{json .Config.Entrypoint}}' $IMG); CMD=$(docker inspect -f '{{json .Config.Cmd}}' $IMG)
C=caimp_$$; docker rm -f $C >/dev/null 2>&1 || true
docker run -d --name $C --network none --entrypoint /bin/bash $IMG -c 'sleep infinity' >/dev/null
docker cp /root/.ccr/ca-bundle.crt $C:/tmp/ccr-ca.crt
docker exec $C bash -c '
set -e
J=$(dirname $(dirname $(readlink -f $(which java))))
KS=$J/lib/security/cacerts; [ -f $KS ] || KS=$J/jre/lib/security/cacerts
mkdir /tmp/cas && cd /tmp/cas && csplit -sz -f c /tmp/ccr-ca.crt "/-----BEGIN CERTIFICATE-----/" "{*}"
n=0; for f in c*; do keytool -importcert -noprompt -trustcacerts -alias ccr-$f -file $f -keystore $KS -storepass changeit >/dev/null 2>&1 && n=$((n+1)); done
cd / && rm -rf /tmp/cas /tmp/ccr-ca.crt; echo imported $n into $KS'
docker commit --change "ENTRYPOINT $EP" --change "CMD $CMD" $C $IMG >/dev/null
docker rm -f $C >/dev/null
