cd /testbed && rm -rf /tmp/s && mkdir -p /tmp/s && cat > /tmp/s/m.py <<'P'
"""m"""
def foo(*args):
    """foo(x)
    foo(x, y)

    Text one.
    """
def bar(*args):
    """bar(x)
    bar
    Text two.
    """
def baz(*args):
    """baz(x)\\
    baz(x, y)

    Text three.
    """
P
echo "import sys; sys.path.insert(0,'/tmp/s'); extensions=['sphinx.ext.autodoc','sphinx.ext.autosummary']; autosummary_generate=False" > /tmp/s/conf.py
printf 'T\n=\n\n.. autosummary::\n\n   m.foo\n   m.baz\n\n.. autofunction:: m.foo\n\n.. autofunction:: m.bar\n\n.. autofunction:: m.baz\n' > /tmp/s/index.rst
python -m sphinx -q -b text /tmp/s /tmp/s/out 2>&1 | tail -8; cat -A /tmp/s/out/index.txt | sed 's/\$$//'
