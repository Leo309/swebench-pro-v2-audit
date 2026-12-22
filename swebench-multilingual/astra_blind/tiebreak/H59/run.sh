cd /testbed && cat > /tmp/x.rb <<'P'
$:.unshift '/testbed/lib'; require 'rubocop'
C=RuboCop::Cop::Layout::EmptyLinesAroundMethodBody
def off(s)
  cfg=RuboCop::Config.new({'AllCops'=>{'TargetRubyVersion'=>3.0},'Layout/EmptyLinesAroundMethodBody'=>{'Enabled'=>true}},'/tmp/.rubocop.yml')
  src=RuboCop::ProcessedSource.new(s,3.0,'/tmp/a.rb'); src.config=cfg if src.respond_to?(:config=); src.registry=RuboCop::Cop::Registry.new([C]) if src.respond_to?(:registry=)
  r=RuboCop::Cop::Commissioner.new([C.new(cfg)],[],raise_error: true).investigate(src); r.offenses.map{|o| o.line}
end
def t(k,s,w); g=off(s); puts "#{k} #{g==w ? 'PASS':'FAIL'} offense lines #{g.inspect}, expected #{w.inspect}"; end
t 'a-good',"def foo(\n  arg\n)\n  # ...\nend\n",[]
t 'a-bad',"def bar(\n  arg\n)\n\n  # ...\nend\n",[4]
t 'b',"def foo(bar,\n        baz); end\n\ndef other; end\n",[]
t 'c',"def foo(\n\n)\n\n  do_something\nend\n",[4]
P
bundle exec ruby /tmp/x.rb
