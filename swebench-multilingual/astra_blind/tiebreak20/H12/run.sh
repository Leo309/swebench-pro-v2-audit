cat > modules/logging/zz_test.go <<'P'
package logging
import ("fmt";"testing";"github.com/caddyserver/caddy/v2";"github.com/caddyserver/caddy/v2/modules/caddyhttp";"go.uber.org/zap";"go.uber.org/zap/zapcore")
func out(f zapcore.Field) string { e:=zapcore.NewMapObjectEncoder(); f.AddTo(e); return fmt.Sprint(e.Fields) }
func TestZZ(t *testing.T){
 c:=CookieFilter{[]cookieFilterAction{{replaceAction,"sessionid","REDACTED"},{deleteAction,"bar",""},{hashAction,"baz",""}}}
 fmt.Println("RES a",out(c.Filter(zap.Array("Cookie",caddyhttp.LoggableStringArray{"myvalue=1; sessionid=ST1","bar=2; baz=3"}))))
 q:=QueryFilter{[]queryFilterAction{{replaceAction,"foo","R"},{deleteAction,"bar",""}}}
 r:=RegexpFilter{RawRegexp:"secret",Value:"X"}; r.Provision(caddy.Context{})
 m:=IPMaskFilter{IPv4MaskRaw:16,IPv6MaskRaw:32}; m.Provision(caddy.Context{})
 h:=HashFilter{}
 fmt.Println("RES b",out(c.Filter(zap.String("k","a=1; sessionid=2; bar=3; baz=4"))),out(q.Filter(zap.String("k","/p?foo=a&bar=b&z=1"))),out(r.Filter(zap.String("k","foo-secret-bar"))),out(m.Filter(zap.String("k","255.255.1.2:80"))),out(m.Filter(zap.String("k","nope"))),out(h.Filter(zap.String("k","v"))))
 fmt.Println("RES c",out(c.Filter(zap.Ints("k",[]int{1,2}))))
}
P
go test ./modules/logging -run TestZZ -v 2>&1 | grep -vE "^(go: down|=== RUN)" | tail -12; rm modules/logging/zz_test.go
