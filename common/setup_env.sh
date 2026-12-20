#!/bin/bash
# Idempotent: start dockerd and the bridge->proxy forwarder, write env.sh.
# Needed only in sandboxes where outbound HTTPS goes through a loopback proxy.
HERE=$(cd "$(dirname "$0")" && pwd)
cd "${1:-$PWD}"   # env.sh is written into this directory (pass swebench-pro-v2 or swebench-multilingual)
if ! docker info >/dev/null 2>&1; then
  setsid nohup dockerd > /tmp/dockerd.log 2>&1 < /dev/null &
  for i in $(seq 20); do docker info >/dev/null 2>&1 && break; sleep 1; done
fi
BR=$(docker network inspect bridge -f '{{(index .IPAM.Config 0).Gateway}}')
if [ -n "${HTTPS_PROXY:-}" ]; then
  P=${HTTPS_PROXY##*:}
  if ! pgrep -f "proxy_forward.py $BR 3128 127.0.0.1 $P" >/dev/null; then
    pkill -f "$HERE/proxy_forward.py" 2>/dev/null
    setsid nohup python3 $HERE/proxy_forward.py $BR 3128 127.0.0.1 $P > /tmp/fwd.log 2>&1 < /dev/null &
    sleep 1
  fi
  echo "export SBP_CONTAINER_PROXY=http://$BR:3128 SBP_CA_BUNDLE=${SSL_CERT_FILE:-/root/.ccr/ca-bundle.crt} SBP_IMAGES=v2" > env.sh
else
  echo "export SBP_IMAGES=v2" > env.sh
fi
echo ready
