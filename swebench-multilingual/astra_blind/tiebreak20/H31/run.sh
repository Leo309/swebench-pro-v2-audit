cat > /tmp/x.rb <<'P'
require 'fastlane'; require 'frameit'; include Frameit; Frameit.config=FastlaneCore::Configuration.create(Frameit::Options.available_options,{}) rescue nil
module FastImage; end rescue nil
$sz=nil; FastImage.define_singleton_method(:size){|p| $sz}
dev=Devices.constants.map{|c| Devices.const_get(c)}
g=->(n,s,pl){$sz=s; Device.detect_device("/tmp/#{n}.png",pl).id rescue 'ERR'}
s=dev.find{|d| d.formatted_name=~/iPhone 13 Pro$/}; puts "a #{g.call('Simulator Screen Shot - iPhone 13 Pro - 2022-07-28',s.resolutions[0],Platform::IOS)}"
dev.each{|d| d.resolutions.each{|r| [d.formatted_name_without_apple,d.id].each{|n| x=g.call("Shot - #{n} - 1",r,d.platform); puts "b #{x==d.id ? 'right':'wrong'} #{n} #{r.join('x')} -> #{x}"}}}
dev.flat_map(&:resolutions).uniq.each{|r| [Platform::IOS,Platform::ANDROID].each{|p| puts "c #{r.join('x')} #{p} -> #{g.call('shot1',r,p)}"}}
P
bundle exec ruby /tmp/x.rb 2>&1 | grep -E "^[abc] |rror" 
