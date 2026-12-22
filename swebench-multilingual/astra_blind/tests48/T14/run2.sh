cat > zz_test.go <<'P'
package gin
import ("fmt";"net/http";"net/http/httptest";"sync";"testing")
func h(n string) HandlerFunc { return func(c *Context){ c.String(200, "%s %v full=%s", n, c.Params, c.FullPath()) } }
func get(e *Engine, p string) string { defer func(){ if r:=recover(); r!=nil { fmt.Println("RES panic", p, r) } }(); w:=httptest.NewRecorder(); q,err:=http.NewRequest("GET",p,nil); if err!=nil {return "bad url"}; e.ServeHTTP(w,q); return fmt.Sprint(w.Code," ",w.Header().Get("Location")," ",w.Body.String()) }
func ctxCall(tag, route, p string){ defer func(){ if r:=recover(); r!=nil { fmt.Println("RES",tag,route,p,"PANIC",r) } }(); w:=httptest.NewRecorder(); c,e:=CreateTestContext(w); e.GET(route, h("H")); c.Request,_=http.NewRequest("GET",p,nil); e.HandleContext(c); fmt.Println("RES",tag,route,p,w.Code,w.Body.String()) }
func routes(e *Engine){ for _,r:=range []string{"/u/:id","/u/:id/posts/:pid","/s/*p","/a/:x/b/:y/c/*z","/static/u/new","/plain","/f/:name.txt"} { e.GET(r,h(r)) } }
func TestZZ(t *testing.T){ SetMode(TestMode)
 ctxCall("a","/hello/:name","/hello/something"); ctxCall("a","/s/*p","/s/x/y"); ctxCall("a","/a/:x/b/:y/c/*z","/a/1/b/2/c/3/4"); ctxCall("b","/plain","/plain")
 for m:=0;m<4;m++ { e:=New(); e.UseRawPath=m&1==1; e.UnescapePathValues=m&2==2; routes(e)
  for _,p:=range []string{"/u/7","/u/7/","/u/a%2Fb","/u/a%20b/posts/%zz","/u/a+b","/u/7/posts/9","/s/","/s","/s/a/b%2Fc","/a/1/b/2/c/3","/a/1/b/2","/static/u/new","/static/u/x","/plain","/plain/","/nope","/f/x.txt"} { fmt.Println("RES b",m,p,get(e,p)) } }
 e:=New(); routes(e); e.GET("/fwd/:to", func(c *Context){ c.Request.URL.Path="/u/"+c.Param("to"); e.HandleContext(c); c.String(200," after=%v",c.Params) }); fmt.Println("RES b fwd",get(e,"/fwd/5")); fmt.Println("RES b fwd",get(e,"/u/6"))
 e.GET("/keep/:k", func(c *Context){ cp:=c.Copy(); p:=c.Params; c.String(200,"%v %v",cp.Params,p) }); fmt.Println("RES b copy",get(e,"/keep/1"))
 var wg sync.WaitGroup; bad:=0; var mu sync.Mutex; for i:=0;i<400;i++ { wg.Add(1); go func(i int){ defer wg.Done(); want:=fmt.Sprintf("200  /u/:id/posts/:pid [{id %d} {pid %d}] full=/u/:id/posts/:pid",i,i+1); if g:=get(e,fmt.Sprintf("/u/%d/posts/%d",i,i+1)); g!=want { mu.Lock(); bad++; mu.Unlock() } }(i) }; wg.Wait(); fmt.Println("RES b concurrent bad",bad)
 e2:=New(); e2.GET("/x/:a",h("x")); get(e2,"/x/1"); e2.GET("/y/:a/:b/:c",h("y")); fmt.Println("RES c late route",get(e2,"/y/1/2/3"))
 w:=httptest.NewRecorder(); c,e3:=CreateTestContext(w); e3.GET("/h/:n",h("h")); for _,p:=range []string{"/h/1","/h/2"} { func(){ defer func(){ if r:=recover();r!=nil{fmt.Println("RES c twice PANIC",r)}}(); c.Request,_=http.NewRequest("GET",p,nil); e3.HandleContext(c); fmt.Println("RES c twice",w.Body.String()) }() }
}
P
go test -v -run TestZZ -count=1 . 2>&1 | grep -v "^\[GIN"; go test -count=1 . 2>&1 | grep -v "^\[GIN" | grep -E "^(---|ok|FAIL|panic)" | head
