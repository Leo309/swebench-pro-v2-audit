# compact diff: cd.sh Txx [O] ; removes noise, cuts lines
h=$1; O=$2; N=${N:-25}; L=${L:-220}; cl(){ grep -v 'conda.sh\|^changed\|PASS: Test' $1 | sed -E 's/@[0-9a-f]{6,8}/@H/g; s/\([0-9.]+s\)//; s/[0-9.]+s$//; s/in [0-9.]+s//'; }
for v in rejected ref; do echo "--- $h base→$v"; diff <(cl $h/out${O}_base.txt) <(cl $h/out${O}_$v.txt) | grep '^[<>]' | cut -c1-$L | head -$N; done
