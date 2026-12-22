cat > /tmp/spy.rb <<'P'
require "logger"
puts "RES logger #{Logger::VERSION}" if ENV["SHOWV"]
module Spy; def initialize(*a, **k); $stderr.puts "SPY #{self.class} shift_age=#{(k[:shift_age] || a[1]).inspect}"; super; end; end
Logger::LogDevice.prepend Spy
P
SHOWV=1 bundle exec ruby -r/tmp/spy.rb -e 1; bundle exec ruby -e 'require "logger"; puts File.read($".grep(/logger\/period/)[0])' | grep -n "daily"
for a in daily weekly monthly 3; do printf "<system>\n <log>\n rotate_age $a\n </log>\n</system>\n<source>\n @type sample\n tag t\n</source>\n<match t>\n @type stdout\n</match>\n" > /tmp/f.conf; rm -rf /tmp/l; mkdir /tmp/l; timeout -s INT 6 bundle exec ruby -r/tmp/spy.rb -Ilib bin/fluentd -c /tmp/f.conf -o /tmp/l/f.log > /tmp/so 2>&1; echo "RES a $a $(cat /tmp/l/* /tmp/so | grep SPY | sort | uniq -c | head -4 | tr '\n' ';')"; done
