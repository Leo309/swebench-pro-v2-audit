(make -j4 MALLOC=libc BUILD_TLS=no 2>&1 | tail -1); ./src/redis-server --port 7001 --daemonize yes --save "" >/dev/null; sleep 1; r(){ echo "$1 [$2] $(./src/redis-cli -p 7001 $2 2>&1)"; }
r - "SET s foobar"; r - "RPUSH l a"; r a "BITCOUNT missing 0"
for c in "BITCOUNT s" "BITCOUNT s 0" "BITCOUNT s 0 0" "BITCOUNT s 1 -1" "BITCOUNT s 5 30 BIT" "BITCOUNT s 5 30 BYTE" "BITCOUNT s 5 30 X" "BITCOUNT s a b" "BITCOUNT missing" "BITCOUNT missing 0 1" "BITCOUNT missing a b" "BITCOUNT l" "BITCOUNT l 0 1" "BITCOUNT s 0 1 BIT x"; do r b "$c"; done
