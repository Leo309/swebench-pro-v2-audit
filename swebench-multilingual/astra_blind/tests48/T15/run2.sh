cat > zz_test.go <<'P'
package gin
import ("fmt";"net/http";"net/http/httptest";"testing")
func TestZZ(t *testing.T){ SetMode(TestMode)
 for m:=0;m<4;m++ { ts,fp:=m&1==1,m&2==2; e:=New(); e.RedirectTrailingSlash=ts; e.RedirectFixedPath=fp
  for _,r:=range []string{"/ping","/path","/Path2","/PATH3","/Path4/","/u/:id","/dir/","/s/*p"} { e.GET(r,func(c *Context){c.String(200,"ok %s %v",c.FullPath(),c.Params)}); e.POST(r,func(c *Context){c.String(200,"ok")}) }
  for _,q:=range []string{"/ping","/ping/","/ping//","/PING","/PING/","//ping","//ping/","/../ping","/../ping/","/path2","/PATH2/","/path3","/path4","/path4/","/PATH4","/Path4","/u/Ab","/u/Ab/","/U/Ab","/U/Ab/","/dir","/DIR","/DIR/","/../dir","/s","/S/x","/none","/NONE/"} { for _,mt:=range []string{"GET","POST"} { func(){ defer func(){ if r:=recover();r!=nil { fmt.Println("RES",ts,fp,mt,q,"PANIC",r) } }()
   w:=httptest.NewRecorder(); req,_:=http.NewRequest(mt,"/",nil); req.URL.Path=q; e.ServeHTTP(w,req); fmt.Println("RES ts",ts,"fp",fp,mt,q,w.Code,w.Header().Get("Location")) }() } } }
}
P
go test -v -run TestZZ -count=1 . 2>&1 | grep RES
