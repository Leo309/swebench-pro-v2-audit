export PYTHONPATH=/testbed; mkdir -p /tmp/w; printf 'import os\nX = 1\n' > /tmp/w/foo.py; cd /tmp/w; sn(){ (cd $1 && find . -name '*.stats' | sort | tr '\n' ' '); }
run(){ python -m pylint --rcfile=/dev/null foo.py 2>&1 | grep -E "rated|Unable|Traceback|Error|obsolescent" | tr '\n' ' '; }
fresh(){ rm -rf /tmp/h /tmp/x /tmp/ph; mkdir /tmp/h; export HOME=/tmp/h; unset XDG_DATA_HOME XDG_CACHE_HOME PYLINTHOME; }
fresh; echo "RES a no xdg: $(run) | $(sn /tmp/h)| home entries: $(ls -A /tmp/h)"; echo "RES b second run remembers: $(run)"
fresh; export XDG_DATA_HOME=/tmp/x XDG_CACHE_HOME=/tmp/x; echo "RES a xdg: $(run) | home: $(ls -A /tmp/h) | x: $(sn /tmp/x)"; echo "RES b second run remembers: $(run)"
fresh; export PYLINTHOME=/tmp/ph; echo "RES b PYLINTHOME: $(run) | $(sn /tmp/ph) | home: $(ls -A /tmp/h)"; echo "RES b PYLINTHOME second: $(run)"; export PYLINTHOME=/tmp/ph/a/b; echo "RES c PYLINTHOME nested new: $(run) | $(ls -d /tmp/ph/a/b 2>&1)"
fresh; mkdir /tmp/h/.pylint.d; echo "RES c old directory present: $(run) | $(ls -A /tmp/h)"
fresh; export HOME=/dev/null; echo "RES b home not a directory: $(run)"; unset HOME; echo "RES b no HOME: $(run)"
fresh; python -m pylint --long-help > /tmp/lh 2>&1; echo "RES b long-help rc=$?"; python -c "import pylint.config as c; print('RES c help', repr(c.ENV_HELP)); print('RES b attrs', [n for n in ('PYLINT_HOME','PYLINTRC','USER_HOME','ENV_HELP','load_results','save_results','find_pylintrc') if not hasattr(c,n)])"
python - <<'P'
import os,sys; os.environ["PYLINTHOME"]="/tmp/ph2"; import pylint.config as c
c.save_results({"by_msg":{},"n":3},"/some/mod.py"); print("RES b roundtrip",c.load_results("/some/mod.py"),c.load_results("/other"))
P
unset HOME; export HOME=/root; cd /testbed; python -m pytest -q -p no:cacheprovider tests/lint tests/test_self.py tests/test_config.py -x -q 2>&1 | tail -4; python -m pytest -q -p no:cacheprovider tests/lint tests/test_self.py tests/test_config.py 2>&1 | grep -E "^FAILED|passed|failed" | head
