(autoreconf -fi >/dev/null 2>&1; [ -f Makefile ] || ./configure --with-oniguruma=builtin --enable-maintainer-mode >/dev/null 2>&1; make -j4 2>&1 | tail -1); git status --porcelain | head -5; J=./jq
r(){ echo "$1 [$2] $(echo '{"title":"T","a":{"b":[1,2,{"c":3}]},"media:content":{"media:credits":"m"},"content":{"credits":"c"}}' | $J -c "$2" 2>&1 | head -2 | tr '\n' ' ')"; }
r a '{title, credits: .["media:content"].["media:credits"]}'; r a '{title, credits: .content.["credits"]}'; r a '{title, credits: .["content"].["credits"]}'
for e in '.a.b[0]' '.a["b"]' '.a.b[]?' '.a.b[1:]' '..|numbers' '.a|.["b"]|.[2].c' '.a.b[2]."c"' '.a."b"' '.["a"]["b"][0]' '[.a.b[]|numbers]' '1.5' '[1,2][0]' '.a as {b:$x}|$x' '.a.b|.[1:][0]' 'reduce .a.b[0,1] as $i (0;.+$i)' '.a?.b' '.a.b[0]?' '.x.y?' '. as [$q]?//1' '"\(.a.b[0])"'; do r c "$e"; done
git show HEAD:tests/jq.test > /tmp/old.test; $J -L tests/modules --run-tests /tmp/old.test 2>&1 | tail -2
