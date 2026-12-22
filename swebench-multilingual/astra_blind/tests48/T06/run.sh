cat > caddyconfig/caddyfile/zz_test.go <<'P'
package caddyfile
import ("fmt";"math/rand";"testing";"os";"strings")
func zz(in string)(s string){ defer func(){ if r:=recover();r!=nil{ s=fmt.Sprint("PANIC ",r) } }(); t,e:=Tokenize([]byte(in),""); if e!=nil {return "ERR "+e.Error()}; for _,x:=range t { s+=fmt.Sprintf("%d:%q/%d ",x.Line,x.Text,x.NumLineBreaks()) }; return s }
func TestZZ(t *testing.T){
 for _,x:=range []string{"templates {\n between <<  >>\n}\n","between << >>\nnext","a <<\tb","a << \nb","<<EOF SAME LINE\nx\nEOF","<<EOF\n\tx\n\tEOF y","a <<<EOF\nx\nEOF","a \"<< x >>\" b","a `<< x >>` b","a \\<<EOF b","a <<\nx"} { fmt.Printf("RES %q => %s\n",x,zz(x)) }
 r:=rand.New(rand.NewSource(7)); al:=[]string{"<<","<<E","E","\n","\n"," ","\t","x","\"","`","{","\\","#","\r\n","<","é","\n\n",">>"}; f,_:=os.Create("/w/fuzz_"+os.Getenv("V")+".txt")
 for i:=0;i<60000;i++ { s:=""; if r.Intn(2)==0 {s="k <<E\n\t"}; for j:=r.Intn(12)+1;j>0;j-- { s+=al[r.Intn(len(al))] }; if r.Intn(2)==0 {s+="\n\tE z\nq"}; fmt.Fprintf(f,"%q\t%q\n",s,zz(s)) }
 f.Close()
}
P
go test ./caddyconfig/caddyfile -run TestZZ -v 2>&1 | grep -E "RES|FAIL|^ok|rror"; rm caddyconfig/caddyfile/zz_test.go; go test ./caddyconfig/caddyfile 2>&1 | tail -5
