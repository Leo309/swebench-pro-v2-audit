cat > tsdb/zz_test.go <<'P'
package tsdb
import ("context";"fmt";"os";"path/filepath";"sort";"strings";"testing";"math"
 "github.com/go-kit/log"
 "github.com/prometheus/prometheus/model/labels"
 "github.com/prometheus/prometheus/tsdb/wlog")
type zzl struct{ s []string }
func (l *zzl) Log(kv ...interface{}) error { x:=fmt.Sprint(kv...); for _,k:=range []string{"snapshot"} { if strings.Contains(x,k) && !strings.Contains(x,"duration") { l.s=append(l.s,strings.TrimSpace(fmt.Sprint(kv...))) } }; return nil }
var _ log.Logger = &zzl{}
func zzOpen(t *testing.T,dir string)(*DB,*zzl){ o:=DefaultOptions(); o.EnableMemorySnapshotOnShutdown=true; o.WALSegmentSize=32*1024; l:=&zzl{}; db,err:=Open(dir,l,nil,o,nil); if err!=nil { fmt.Println("RES open err",strings.ReplaceAll(err.Error(),dir,"")); t.FailNow() }; db.DisableCompactions(); return db,l }
func zzAdd(db *DB,name string,from,n int){ a:=db.Appender(context.Background()); for i:=0;i<n;i++ { if _,err:=a.Append(0,labels.FromStrings("n",name),int64(from+i),1); err!=nil { fmt.Println("RES append err",err); break } }; a.Commit() }
func zzCount(db *DB)string{ q,_:=db.Querier(context.Background(),math.MinInt64,math.MaxInt64); defer q.Close(); ss:=q.Select(true,nil,labels.MustNewMatcher(labels.MatchRegexp,"n",".+")); r:=""; for ss.Next(){ s:=ss.At(); it:=s.Iterator(nil); c:=0; for it.Next()!=0 { c++ }; r+=fmt.Sprint(s.Labels().Get("n"),"=",c," ") }; return r }
func zzSnaps(dir string)string{ m,_:=filepath.Glob(filepath.Join(dir,"chunk_snapshot*")); r:=[]string{}; for _,x:=range m { r=append(r,filepath.Base(x)) }; sort.Strings(r); return strings.Join(r,",") }
func zzSeg(dir string)string{ a,b,_:=wlog.Segments(filepath.Join(dir,"wal")); return fmt.Sprint("wal ",a,"-",b) }
func zzLast(dir string)string{ n,i,o,err:=LastChunkSnapshot(dir); return fmt.Sprint("last ",strings.TrimPrefix(n,dir)," ",i," ",o," ",err) }
func TestZZ(t *testing.T){
 { dir:=t.TempDir(); db,_:=zzOpen(t,dir); zzAdd(db,"old",0,50); db.Close(); s:=zzSnaps(dir); os.Rename(filepath.Join(dir,s),filepath.Join(dir,"chunk_snapshot.178079.0114884608")); fmt.Println("RES a after first",len(strings.Split(zzSnaps(dir),",")),zzSeg(dir))
   for k:=0;k<3;k++ { db,l:=zzOpen(t,dir); fmt.Println("RES a open",k,zzCount(db),"| errs",len(l.s)>1,zzLast(dir)); zzAdd(db,fmt.Sprint("new",k),1000*(k+1),40); db.Close(); fmt.Println("RES a closed",k,zzSnaps(dir),zzSeg(dir)) } }
 { dir:=t.TempDir(); for k:=0;k<5;k++ { db,_:=zzOpen(t,dir); fmt.Println("RES b open",k,zzCount(db)); zzAdd(db,fmt.Sprint("s",k%2),1000*(k+1),3000); db.Close(); fmt.Println("RES b closed",k,zzSnaps(dir),zzSeg(dir),zzLast(dir)) } }
 for _,mode:=range []string{"wal removed","wal emptied","older segments removed"} { dir:=t.TempDir(); db,_:=zzOpen(t,dir); zzAdd(db,"x",0,20000); db.Close(); w:=filepath.Join(dir,"wal")
   switch mode { case "wal removed": os.RemoveAll(w); case "wal emptied": os.RemoveAll(w); os.MkdirAll(w,0o777); default: _,last,_:=wlog.Segments(w); for i:=0;i<last;i++ { os.Remove(wlog.SegmentName(w,i)) } }
   fmt.Println("RES b2",mode,zzSeg(dir),zzLast(dir)); db,_=zzOpen(t,dir); fmt.Println("RES b2",mode,"open",zzCount(db)); zzAdd(db,"y",100000,10); db.Close(); fmt.Println("RES b2",mode,"closed",zzSnaps(dir),zzSeg(dir)); db,_=zzOpen(t,dir); fmt.Println("RES b2",mode,"open again",zzCount(db)); db.Close() }
 { dir:=t.TempDir(); for _,n:=range []string{"chunk_snapshot.000001.0000000010","chunk_snapshot.000002.0000000005","chunk_snapshot.000002.0000000020","chunk_snapshot.000003.0000000000.tmp","chunk_snapshot.x"} { os.MkdirAll(filepath.Join(dir,n),0o777) }; fmt.Println("RES b3",zzLast(dir)); fmt.Println("RES b3 delete",DeleteChunkSnapshots(dir,2,20),zzSnaps(dir)); fmt.Println("RES b3 none",zzLast(t.TempDir())) }
}
P
go test ./tsdb -v -run 'TestZZ$' -count=1 2>&1 | grep -E "RES|zz_test|FAIL|panic|^ok" | cut -c1-300
go test ./tsdb -v -run 'Snapshot|TestHead|TestOpen|TestWAL' -count=1 2>&1 | grep -E "^\s*--- FAIL|^ok|^FAIL" | head
