[ "$V" = base ] || make -C src -j4 redis-server redis-cli > /tmp/mk 2>&1 || tail -3 /tmp/mk
cd /tmp; cat > g.py <<'P'
L=9223372036854775807; r=[-L-1,-L,-500,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,500,2**31-1,2**32,L]
import sys
ks=['missing','empty','k1','k3','k6','num']
for k in ks:
  for s in r:
    for e in r:
      for c in (['GETRANGE'] if (s,e)!=(0,-500) else ['GETRANGE','SUBSTR']): print(c,k,s,e)
P
python3 g.py > cmds; S=/tmp/r.sock; /testbed/src/redis-server --port 0 --unixsocket $S --save "" --daemonize yes > /dev/null; sleep 1; C="/testbed/src/redis-cli -s $S"; $C set empty "" >/dev/null; $C set k1 a >/dev/null; $C set k3 cat >/dev/null; $C set k6 abcdef >/dev/null; $C set num 12345 > /dev/null; $C hset h a 1 >/dev/null
$C --no-raw < cmds > res; paste -d' ' cmds res | sed 's/^/RES /'; wc -l < cmds
for c in "getrange h 0 -500" "getrange k3 a 1" "getrange k3 0" "substr k3 1 -500" "substr k3 0 -1"; do echo "RES x $c $($C --no-raw $c 2>&1)"; done; $C shutdown nosave
