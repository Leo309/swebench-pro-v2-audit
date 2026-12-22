cat > caddyconfig/caddyfile/zz_test.go <<'P'
package caddyfile
import ("fmt";"math/rand";"testing";"os";"strings")
func zz(in []byte)(s string, p bool){ defer func(){ if r:=recover();r!=nil{ s=fmt.Sprint("PANIC ",r); p=true } }(); t,e:=Tokenize(in,""); if e!=nil {return "ERR "+e.Error(),false}; for _,x:=range t { s+=fmt.Sprintf("%d:%q/%d ",x.Line,x.Text,x.NumLineBreaks()) }; return s,false }
func TestZZ(t *testing.T){
 for _,x:=range []string{"heredoc <<s\n\t\t\t\xff\n\t\t\ts\n\t","<<s\n\xff\xff\ns","<<\xff\n\xff\n\xff","heredoc <<EOF\n\xe2\x82\n  EOF x\ny"} { s,_:=zz([]byte(x)); fmt.Println("RES a",s) }
 for _,x:=range []string{"respond <<EOF\n    héllo 世界\n      in é\n    EOF 200\nnext line\n","a <<世\n\tü\n\t世 b\nc"} { s,_:=zz([]byte(x)); fmt.Println("RES c",s) }
 r:=rand.New(rand.NewSource(7)); al:=[]string{"<<E","E","\n"," ","\t","x","\"","`","{","\\","#","\r\n","<<EE","é","\xff","世"}; pa,pn:=0,0; f,_:=os.Create("/w/fuzz_"+os.Getenv("V")+".txt")
 for i:=0;i<60000;i++ { lim:=len(al); if i%2==0 {lim=13}; s:=""; if r.Intn(2)==0 {s="k <<E\n"}; for j:=r.Intn(12)+1;j>0;j-- { s+=al[r.Intn(lim)] }; if r.Intn(2)==0 {s+="\n\tE z\nq"}; o,p:=zz([]byte(s)); if p { if i%2==0 {pa++} else {pn++} }; fmt.Fprintf(f,"%d\t%q\t%s\n",i%2,s,strings.ReplaceAll(o,"\n","|")) }
 f.Close(); fmt.Println("RES b panics ascii",pa,"non-ascii",pn)
}
P
V=$(git diff --quiet && echo base || (grep -q "Remove the trailing" caddyconfig/caddyfile/lexer.go && echo ref || echo rejected)); export V
go test ./caddyconfig/caddyfile -run TestZZ -v 2>&1 | grep -E "RES|FAIL|^ok|rror"; rm caddyconfig/caddyfile/zz_test.go
go test ./caddyconfig/... 2>&1 | grep -v "no test files" | tail -30; go test ./caddytest/integration -run TestCaddyfileAdaptToJSON 2>&1 | tail -15
