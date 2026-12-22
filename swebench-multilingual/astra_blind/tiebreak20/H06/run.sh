cat > binding/zz_test.go <<'P'
package binding
import ("bytes";"fmt";"mime/multipart";"net/http";"testing")
func zz(s any, file string, text string) error {
 var b bytes.Buffer; w:=multipart.NewWriter(&b); w.WriteField("name","n")
 if file=="empty" { w.CreatePart(map[string][]string{"Content-Disposition":{`form-data; name="file"; filename=""`},"Content-Type":{"application/octet-stream"}}) }
 if file=="real" { p,_:=w.CreateFormFile("file","f.txt"); p.Write([]byte("hi")) }
 if text!="" { w.WriteField("file",text) }
 w.Close(); r,_:=http.NewRequest("POST","/",&b); r.Header.Set("Content-Type",w.FormDataContentType()); return FormMultipart.Bind(r,s)
}
type o struct{ Name string `form:"name" binding:"required"`; File *multipart.FileHeader `form:"file"` }
type q struct{ File *multipart.FileHeader `form:"file" binding:"required"` }
func TestZZ(t *testing.T){
 var x o; e:=zz(&x,"empty",""); fmt.Println("RES a err:",e!=nil,"nil:",x.File==nil)
 var y q; e=zz(&y,"empty",""); fmt.Println("RES b err:",e!=nil)
 var z o; e=zz(&z,"real",""); fmt.Println("RES c err:",e!=nil,"name:",z.File!=nil&&z.File.Filename=="f.txt")
 var v o; e=zz(&v,"","abc"); fmt.Println("RES d err:",e!=nil,"nil:",v.File==nil)
}
P
go test ./binding -run TestZZ -v 2>&1 | grep -E "RES|FAIL|ok|rror" ; rm binding/zz_test.go
