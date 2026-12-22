cat > /tmp/t.rb <<'P'
$:.unshift "/testbed/fastlane/lib","/testbed/fastlane_core/lib"; require "fastlane"; require "tmpdir"
Fastlane.load_actions; Z=Fastlane::Actions::ZipAction; module Fastlane::Actions; def self.sh(*c); puts "RES cmd "+c.inspect.gsub(Dir.tmpdir,"TMP"); ""; end; end
d="/tmp/zz"; FileUtils.mkdir_p(d+"/App.app"); File.write(d+"/App.app/x","1")
def go(n); begin; r=yield; puts "RES #{n} #{r}"; rescue => e; puts "RES #{n} ERR #{e.class} #{e.message[0,80]}"; end; end
$p1={path:d+"/App.app",output_path:d+"/o.zip"}
go("a"){Z.run($p1)}; go("a path only"){Z.run(path:d+"/App.app")}; go("a include only"){Z.run($p1.merge(include:["*.x"]))}; go("a exclude only"){Z.run($p1.merge(exclude:["*.y"]))}
go("b empty"){Z.run($p1.merge(include:[],exclude:[]))}; go("b both"){Z.run($p1.merge(include:["a","b/*"],exclude:[".git/*"],password:"p",verbose:true,symlinks:true))}
go("b lane"){Fastlane::FastFile.new.parse("lane :t do\n zip(path: '#{d}/App.app', output_path: '#{d}/l.zip')\nend").runner.execute(:t)}
go("b lane excl"){Fastlane::FastFile.new.parse("lane :t do\n zip(path: '#{d}/App.app', output_path: '#{d}/l.zip', exclude: ['q'])\nend").runner.execute(:t)}
go("b attrs"){r=Z::Runner.new($p1); [r.include,r.exclude].inspect}
P
bundle exec ruby /tmp/t.rb > /tmp/o 2>&1; grep ^RES /tmp/o || tail -5 /tmp/o
