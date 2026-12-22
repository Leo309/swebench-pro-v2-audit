export SSL_CERT_FILE=/ca.crt
export GOFLAGS=-mod=mod
go build -o /tmp/prom ./cmd/prometheus 2>&1 | tail -3; ls web/ui/static >/dev/null 2>&1; cd /tmp
printf "global:\n  scrape_interval: 1s\nscrape_configs:\n- job_name: a\n  static_configs: [{targets: ['localhost:9095']}]\nremote_write:\n- url: http://127.0.0.1:1/w\n" > ag.yml; printf "global:\n  scrape_interval: 1s\nscrape_configs:\n- job_name: a\n  static_configs: [{targets: ['localhost:9095']}]\n" > sv.yml; echo "bogus: 1" > badweb.yml; echo "x: [" > bad.yml
sum(){ echo "RES $1 rc=$2 panic=$(grep -c '^panic' l) bye=$(grep -c 'See you next time' l) nilptr=$(grep -c 'nil pointer' l) ready=$(grep -c 'Server is ready\|Agent WAL storage started\|TSDB started' l) enginewarn=$(grep -c 'Closing query engine failed' l) $(grep -m1 -oE 'Unable to[^"]*|Error loading config[^"]*' l)"; }
r(){ n=$1; sig=$2; shift 2; rm -rf d da; ./prom "$@" --web.listen-address=127.0.0.1:9095 > l 2>&1 & p=$!; sleep 4; [ -n "$HIT" ] && (wget -qO- "http://127.0.0.1:9095/api/v1/query?query=1%2B1" 2>&1 || curl -s "http://127.0.0.1:9095/api/v1/query?query=1%2B1") | cut -c1-90 | sed "s/^/RES $n query /"; [ $sig != none ] && kill -$sig $p; wait $p; sum "$n" $?; }
AG="--enable-feature=agent --config.file=ag.yml --storage.agent.path=da"; SV="--config.file=sv.yml --storage.tsdb.path=d"
r "a agent INT" INT $AG; r "a agent TERM" TERM $AG; HIT=1 r "b server INT" INT $SV; r "b server TERM" TERM $SV
r "c agent bad web config" none $AG --web.config.file=badweb.yml; r "b server bad web config" none $SV --web.config.file=badweb.yml
./prom --config.file=sv.yml --storage.tsdb.path=d0 --web.listen-address=127.0.0.1:9095 >/dev/null 2>&1 & Z=$!; sleep 3; r "c agent port in use" none $AG; r "b server port in use" none $SV; kill $Z; wait $Z
r "b server bad config" none --config.file=bad.yml --storage.tsdb.path=d
