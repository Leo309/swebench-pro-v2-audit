cat > promql/zz_test.go <<'P'
package promql
import ("context";"fmt";"strings";"testing";"time";"github.com/prometheus/prometheus/promql/parser";"github.com/prometheus/prometheus/pkg/labels")
func TestZZ(t *testing.T){
 test,err:=NewTest(t,"load 1m\n  x{a=\"1\"} 3 3 3\n  x{a=\"2\"} -4 -4 -4\n  y{a=\"1\"} 4 4 4\n  y{a=\"2\"} 3 3 3\n  atan2_total{a=\"1\"} 8 8 8\n  s{atan2=\"p\"} 1 1 1\n  s{atan2=\"q\"} 2 2 2\n"); if err!=nil { t.Fatal(err) }; defer test.Close(); if err:=test.Run(); err!=nil { t.Fatal(err) }
 app:=test.Storage().Appender(context.Background()); for i:=0;i<3;i++ { if _,err:=app.Append(0,labels.FromStrings("__name__","atan2","a","1","atan2","l"),int64(i*60000),7); err!=nil { t.Fatal(err) } }; app.Commit(); if t2,err:=NewTest(t,"load 1m\n  atan2{a=\"1\"} 7\n"); err!=nil { fmt.Println("RES b2 load line in a rule test:",err) } else { t2.Close(); fmt.Println("RES b2 load line in a rule test: ok") }
 g:=map[string][]string{"a":{"1 atan2 2","10 atan2 -20","0 atan2 0","NaN atan2 1","Inf atan2 -Inf","(1 atan2 2) * 4","x atan2 y","x atan2 2","2 atan2 x"},
 "b":{"1 + 2 * 3 ^ 2 % 5 - 4 / 2","-x","x * y","x > bool 1","x and y","x * on(a) group_left y","sum by (a) (x)","sum by (atan2) (s)","sum without (atan2) (s)","s{atan2=\"p\"}","atan2_total","{__name__=\"atan2\"}","x offset 1m","max_over_time(x[2m])","1 / 0","time() - 60","scalar(x{a=\"1\"}) + 1","label_replace(x,\"atan2\",\"$1\",\"a\",\"(.*)\")","s * ignoring(atan2) group_left x","atan(1)","1 == 1","1 unless 2","\"a\"","sum(atan2_total) by (atan2)"},
 "b2":{"atan2","atan2{a=\"1\"}","atan2 + 1","sum(atan2)","rate(atan2[2m])","atan2 atan2 atan2"},
 "c":{"1 + 1 atan2 2 * 3","2 ^ 1 atan2 1","1 atan2 on(a) 2","x atan2 bool y","x atan2 on(a) group_left y","x atan2 ignoring(a) y","x ATAN2 y","s on(atan2) s","s * on(atan2) s"}}
 for _,k:=range []string{"a","b","b2","c"} { for _,q:=range g[k] { func(){ defer func(){ if r:=recover();r!=nil { fmt.Println("RES",k,q,"PANIC",r) } }(); qq,err:=test.QueryEngine().NewInstantQuery(test.Queryable(),q,time.Unix(120,0)); if err!=nil { fmt.Println("RES",k,q,"PARSE ERR",strings.Split(err.Error(),"\n")[0]); return }; r:=qq.Exec(context.Background()); if r.Err!=nil { fmt.Println("RES",k,q,"ERR",r.Err); return }; e,_:=parser.ParseExpr(q); fmt.Println("RES",k,q,"=>",strings.ReplaceAll(fmt.Sprint(r.Value),"\n"," ; "),"| prints as",e) }() } }
}
P
go test ./promql -v -run 'TestZZ$' -count=1 2>&1 | grep -E "RES|zz_test|FAIL|panic" | cut -c1-300
go test ./promql/... -count=1 2>&1 | grep -E "^\s*--- FAIL|^ok|^FAIL" | head
