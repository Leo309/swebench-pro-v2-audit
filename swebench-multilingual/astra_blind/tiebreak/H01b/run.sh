cd /testbed && mkdir -p /tmp/t && cd /tmp/t && cat > test_x.py <<'P'
import pytest
class Base: pass
@pytest.mark.foo
class Foo(Base): pass
@pytest.mark.bar
class Bar(Base): pass
class TestDings(Foo, Bar):
    def test_a(self, request):
        n={m.name for m in request.node.iter_markers()}; print("RESULT a", n); assert {"foo","bar"}<=n
@pytest.mark.foo
@pytest.mark.foo
class TestTwice:
    def test_b(self, request):
        n=len(list(request.node.iter_markers("foo"))); print("RESULT b", n); assert n==2
class A:
    pass
A=pytest.mark.prio(1)(A)
@pytest.mark.prio(2)
class TestC(A):
    def test_d(self, request):
        n=request.node.get_closest_marker("prio").args; print("RESULT d", n); assert n==(2,)
P
cat > test_y.py <<'P'
import pytest
class Arr:
    def __eq__(self,o): raise ValueError("ambiguous")
@pytest.mark.data(Arr())
@pytest.mark.data(Arr())
class TestData:
    def test_c(self, request): assert len(list(request.node.iter_markers("data")))==2
P
for f in test_x.py test_y.py; do python -m pytest -p no:cacheprovider -q -rA $f 2>&1 | grep -E "^RESULT|^PASSED|^FAILED|^ERROR|ValueError|passed|failed|error"; done
