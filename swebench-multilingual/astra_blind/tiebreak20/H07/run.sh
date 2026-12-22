cat > /tmp/x.rb <<'P'
$:.unshift '/testbed/lib'; require 'fluent/load' rescue nil
require 'fluent/plugin/out_forward'; require 'socket'; require 'msgpack'; require 'base64'
class L; attr_reader :e; def initialize; @e=[]; end; def error(m,h={}); @e<<"#{m} #{h[:error].class}: #{h[:error]&.message}"; end; def method_missing(*a); end; def respond_to_missing?(*a); true; end; end
N=Struct.new(:host,:port){def disable!; end}
def mk
  l=L.new; o=Fluent::Plugin::ForwardOutput.allocate; h=Fluent::Plugin::ForwardOutput::AckHandler.new(timeout:10,log:l,read_length:1000)
  cm=Object.new; def cm.close(s); s.close rescue nil; end
  {:@ack_handler=>h,:@connection_manager=>cm,:@ack_check_mutex=>Mutex.new,:@log=>l}.each{|k,v| o.instance_variable_set(k,v)}
  done=[]; o.define_singleton_method(:commit_write){|c| done<<c}; o.define_singleton_method(:rollback_write){|c,**k| done<<[:rb,c]}; o.define_singleton_method(:log){l}
  a,b=UNIXSocket.pair; h.create_ack('cid',N.new('h',1)).enqueue(a); [o,l,a,b,done]
end
o,l,a,b,done=mk
def a.recv(n); sleep 0.3; super; end
b.write({'ack'=>Base64.encode64('cid')}.to_msgpack)
2.times.map{Thread.new{o.send(:ack_check,0.2)}}.each{|t| t.join(5)}
puts "a handled #{done.inspect} errors #{l.e.inspect}"
o,l,a,b,done=mk; a.close; o.send(:ack_check,0.2); puts "b errors #{l.e.inspect}"
P
bundle exec ruby /tmp/x.rb 2>&1 | tail -5
