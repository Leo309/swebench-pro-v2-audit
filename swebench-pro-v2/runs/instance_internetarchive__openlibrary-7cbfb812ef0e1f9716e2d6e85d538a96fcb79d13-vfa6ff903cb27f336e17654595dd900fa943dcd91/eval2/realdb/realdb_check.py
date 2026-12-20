"""Same four scenarios as tests/core/test_observations_persistence.py, but against a real
web.py database (sqlite, in-memory file) instead of the test's string-matching _FakeStore."""
import os, sys, tempfile, web
from openlibrary.core import observations as m
from openlibrary.core.observations import Observations

def fresh():
    path = tempfile.mktemp(suffix='.sqlite')
    d = web.database(dbn='sqlite', db=path)
    d.printing = False
    d.query("""CREATE TABLE observations (
        work_id INTEGER not null, edition_id INTEGER default -1, username text not null,
        observation_type INTEGER not null, observation_value INTEGER not null,
        primary key (work_id, edition_id, username, observation_value, observation_type))""")
    m.db.get_db = lambda: d
    return d

def stored(u, w):
    recs = Observations.get_patron_observations(u, w)
    return len(recs), {tuple(Observations.get_key_value_pair(r['type'], r['value'])) for r in recs}

ok = True
def check(name, got, want):
    global ok
    good = got == want
    ok &= good
    print(('PASS' if good else 'FAIL'), name, got)

fresh()
Observations.persist_observations('patron', '1', [{'pace': 'slow'}, {'genres': 'mystery'}])
Observations.persist_observations('patron', '1', [{'pace': 'slow'}, {'fictionality': 'fiction'}])
check('syncs', stored('patron', '1')[1], {('pace', 'slow'), ('fictionality', 'fiction')})

fresh()
sub = [{'pace': 'slow'}, {'fictionality': 'fiction'}]
Observations.persist_observations('patron', '1', sub)
Observations.persist_observations('patron', '1', sub)
check('no-dup', stored('patron', '1'), (2, {('pace', 'slow'), ('fictionality', 'fiction')}))

fresh()
Observations.persist_observations('patron', '1', [{'pace': 'slow'}])
Observations.persist_observations('patron', '2', [{'genres': 'mystery'}])
Observations.persist_observations('patron', '1', [{'fictionality': 'fiction'}])
check('work-scope-1', stored('patron', '1')[1], {('fictionality', 'fiction')})
check('work-scope-2', stored('patron', '2')[1], {('genres', 'mystery')})

fresh()
Observations.persist_observations('alice', '1', [{'pace': 'slow'}])
Observations.persist_observations('bob', '1', [{'pace': 'slow'}])
Observations.persist_observations('alice', '1', [{'fictionality': 'fiction'}])
check('patron-scope-alice', stored('alice', '1')[1], {('fictionality', 'fiction')})
check('patron-scope-bob', stored('bob', '1')[1], {('pace', 'slow')})
print('ALL_OK' if ok else 'SOME_FAILED')
sys.exit(0 if ok else 1)
