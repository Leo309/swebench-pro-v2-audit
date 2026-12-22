mk(){ rm -rf /tmp/s; mkdir -p /tmp/s/_plugins; printf "title: t\nurl: http://x.y\n$1" > /tmp/s/_config.yml; }
go(){ n=$1; for c in build doctor; do bundle exec ruby -Ilib exe/jekyll $c -s /tmp/s -d /tmp/s/_site --trace > /tmp/o 2>&1; rc=$?; echo "RES $n $c rc=$rc conflicts=$(grep -c 'Conflict:' /tmp/o) $(sed 's/\x1b\[[0-9;]*m//g' /tmp/o | grep -E '^ +- |Error' | tr -s ' ' | sort | tr '\n' ';' | cut -c1-300)"; done; }
P(){ mkdir -p $(dirname /tmp/s/$1); printf -- "---\n$2\n---\nhi $1\n" > /tmp/s/$1; }
mk "include: ['_guides']\ncollections:\n  guides:\n    output: true\n"; P _guides/one.md "permalink: /g/one/"; go "a include+collection"
mk "include: ['_guides']\ncollections:\n  guides:\n    output: true\n    permalink: /guides/:path/\npermalink: pretty\n"; P _guides/two.md "permalink: /guides/two/index.html"; go "a index"
mk ""; P a.md "permalink: /x/"; P b.md "permalink: /x/"; go "b two pages"; mk ""; P a.md "permalink: /x/"; P b.md "permalink: /x/"; P d/c.md "permalink: /x/"; go "b three pages"; mk ""; P a.md "t: 1"; go "b no conflict"
mk "collections:\n  gu:\n    output: true\n"; P _gu/a.md "permalink: /q/"; P _gu/b.md "permalink: /q/"; go "b two docs"
mk "collections:\n  gu:\n    output: true\n"; P _gu/a.md "permalink: /q/"; P q.md "permalink: /q/"; go "b doc and page"
mk ""; P a.md "permalink: /st.txt"; echo raw > /tmp/s/st.txt; go "b page and static"
mk ""; P _posts/2020-01-01-a.md "permalink: /p/"; P _posts/2020-01-02-b.md "permalink: /p/"; go "b two posts"
G='module Z; class %s < Jekyll::Generator; def generate(s); p=Jekyll::PageWithoutAFile.new(s, s.source, "", "feed.xml"); p.content="%s"; p.data["layout"]=nil; s.pages << p; end; end; end\n'
mk ""; printf "$G" A one > /tmp/s/_plugins/a.rb; printf "$G" B two > /tmp/s/_plugins/b.rb; go "b2 two generated pages, same name"
mk ""; printf "$G" A one > /tmp/s/_plugins/a.rb; P feed.xml "layout: null"; go "b3 generated page and file, same name"
mk "include: ['~x']\n"; P '~x/a.md' "permalink: /x/"; P b.md "permalink: /x/"; go "b4 ~ directory"
