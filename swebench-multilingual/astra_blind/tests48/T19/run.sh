cat > /tmp/t.rb <<'P'
$:.unshift "lib"; require "fpm"; require "fpm/package/deb"; require "tmpdir"; require "open3"
L=Cabin::Channel.get; L.level=:fatal
def one(tag, list); Dir.mktmpdir{|d| p=FPM::Package::Deb.new; p.name="x"; p.version="1.0"; p.maintainer="a <a@b.c>"; p.provides=list.dup; f="#{d}/o.deb"
 begin; p.output(f); o,s=Open3.capture2e("dpkg-deb","-f",f,"Provides"); i,s2=Open3.capture2e("dpkg-deb","-I",f); r="field=#{o.strip.inspect}"
  c=File.join(d,"c"); system("dpkg-deb","-R",f,c); b,st=Open3.capture2e("dpkg-deb","-b",c,"#{d}/r.deb"); r+=" dpkg-deb-build=#{st.success? ? "ok" : "FAIL"} #{b.lines.grep(/warning|error/).map{|x|x.sub(/.*(warning|error)/,'\1').gsub(d,"").strip}.uniq.first(2).join(" / ")}"
 rescue Exception=>e; r="RAISE #{e.class}"; ensure; p.cleanup; end; puts "RES #{tag} #{list.inspect} #{r}" } end
["foo (<< 1.0.0-54)","foo (>= 1.0)","foo (<= 1)","foo (>> 1)"].each{|x| one("a",[x])}
["foo","foo-bar","foo = 1.0","foo = 1.0-1","foo (= 1.0)","foo (=1.0)","foo (= 1:1.0-1)","foo (= 1.0~rc1+b2)","foo (= 1.0-1ubuntu2)","Foo_Bar","Foo_Bar (= 1.0)","foo_bar = 1.0","libfoo.so.1","libstdc++6","libstdc++6 (= 5)","python3.8 (= 3.8)","gem-x-1.0 = 1.0","rubygem-x = 1.0.0","foo:amd64","foo:any (= 1)","foo  (= 1.0)","foo(= 1.0)","foo (= 2020-01-02-3)","foo (= 1.2.3.4~beta-0~x)"].each{|x| one("b",[x])}
one("b",["foo","bar = 2","baz (= 3)"]); one("b",[]); one("b2",["foo (= 1), bar (= 2)"]); one("b2",["foo, bar"]); one("b2",["foo (= 1), bar"])
["foo (= v1.0)","foo (= )","foo (1.0)","foo <<1.0","foo>=1.0","foo << 1.0","foo (= 1.0"," foo ","foo = v1","foo = 1.0 beta"].each{|x| one("c",[x])}
P
ruby -rbundler/setup /tmp/t.rb 2>&1 | grep -v "^D, \|warn" | cut -c1-300 || true
