cat > internal/terraform/zz_test.go <<'P'
package terraform
import ("fmt";"sort";"strings";"testing";"github.com/hashicorp/terraform/internal/addrs";"github.com/hashicorp/terraform/internal/configs/configschema";"github.com/hashicorp/terraform/internal/plans";"github.com/hashicorp/terraform/internal/providers";"github.com/hashicorp/terraform/internal/states";"github.com/zclconf/go-cty/cty"
 testing_provider "github.com/hashicorp/terraform/internal/providers/testing")
func zzPaths(p []cty.PathValueMarks) string { o:=[]string{}; for _,m:=range p { o=append(o,fmt.Sprintf("%#v",m.Path)) }; sort.Strings(o); return strings.Join(o," ; ") }
func TestZZ(t *testing.T){
 str:=func(sens bool)*configschema.Attribute{ return &configschema.Attribute{Type:cty.String,Optional:true,Sensitive:sens} }
 blk:=func(n configschema.NestingMode,sens bool)*configschema.NestedBlock{ return &configschema.NestedBlock{Nesting:n,Block:configschema.Block{Attributes:map[string]*configschema.Attribute{"foo":str(sens),"bar":str(false)}}} }
 obj:=func(n configschema.NestingMode,sens bool)*configschema.Attribute{ return &configschema.Attribute{Optional:true,NestedType:&configschema.Object{Nesting:n,Attributes:map[string]*configschema.Attribute{"foo":str(sens),"bar":str(false)}}} }
 deep:=&configschema.NestedBlock{Nesting:configschema.NestingList,Block:configschema.Block{BlockTypes:map[string]*configschema.NestedBlock{"inner":blk(configschema.NestingSet,true)}}}
 setdeep:=&configschema.NestedBlock{Nesting:configschema.NestingSet,Block:configschema.Block{BlockTypes:map[string]*configschema.NestedBlock{"inner":blk(configschema.NestingList,true)}}}
 objdeep:=&configschema.Attribute{Optional:true,NestedType:&configschema.Object{Nesting:configschema.NestingList,Attributes:map[string]*configschema.Attribute{"in":obj(configschema.NestingSet,true)}}}
 schema:=&configschema.Block{Attributes:map[string]*configschema.Attribute{"id":{Type:cty.String,Computed:true},"top":str(true),"sets":obj(configschema.NestingSet,true),"lists":obj(configschema.NestingList,true),"maps":obj(configschema.NestingMap,true),"one":obj(configschema.NestingSingle,true),"plainset":obj(configschema.NestingSet,false),"objdeep":objdeep},
  BlockTypes:map[string]*configschema.NestedBlock{"set":blk(configschema.NestingSet,true),"list":blk(configschema.NestingList,true),"map":blk(configschema.NestingMap,true),"single":blk(configschema.NestingSingle,true),"plain":blk(configschema.NestingSet,false),"deep":deep,"setdeep":setdeep}}
 run:=func(tag,body,body2,out string){ defer func(){ if r:=recover(); r!=nil { fmt.Println("RES",tag,"PANIC",strings.Split(fmt.Sprint(r),"\n")[0]) } }()
  p:=new(testing_provider.MockProvider); p.GetProviderSchemaResponse=getProviderSchemaResponseFromProviderSchema(&providerSchema{ResourceTypes:map[string]*configschema.Block{"test_object":schema}})
  p.PlanResourceChangeFn=func(r providers.PlanResourceChangeRequest)(resp providers.PlanResourceChangeResponse){ resp.PlannedState=r.ProposedNewState; if !r.ProposedNewState.IsNull() && r.PriorState.IsNull() { m:=r.ProposedNewState.AsValueMap(); m["id"]=cty.UnknownVal(cty.String); resp.PlannedState=cty.ObjectVal(m) }; return }
  p.ApplyResourceChangeFn=func(r providers.ApplyResourceChangeRequest)(resp providers.ApplyResourceChangeResponse){ if r.PlannedState.IsNull(){ resp.NewState=r.PlannedState; return }; m:=r.PlannedState.AsValueMap(); m["id"]=cty.StringVal("z"); resp.NewState=cty.ObjectVal(m); return }
  prov:=map[addrs.Provider]providers.Factory{addrs.NewDefaultProvider("test"):testProviderFuncFixed(p)}
  st:=states.NewState(); s:=""
  for i,b:=range []string{body,body,body2} { m:=testModuleInline(t,map[string]string{"main.tf":"resource \"test_object\" \"a\" {\n"+b+"\n}\n"+out}); ctx:=testContext2(t,&ContextOpts{Providers:prov}); plan,d:=ctx.Plan(m,st,SimplePlanOpts(plans.NormalMode,testInputValuesUnset(m.Module.Variables)))
   if d.HasErrors() { s+=fmt.Sprintf(" [%d plan ERR %.90s]",i,strings.ReplaceAll(d.Err().Error(),"\n"," ")); break }
   c:=plan.Changes.ResourceInstance(mustResourceInstanceAddr("test_object.a")); s+=fmt.Sprintf(" [%d %s marks %s]",i,c.Action,zzPaths(c.AfterValMarks))
   if i==2 {break}; st2,d:=ctx.Apply(plan,m,nil); if d.HasErrors(){ s+=" apply ERR "+strings.ReplaceAll(d.Err().Error(),"\n"," "); break }; st=st2; r:=st.ResourceInstance(mustResourceInstanceAddr("test_object.a")).Current; s+=" state "+string(r.AttrsJSON[:0])+zzPaths(r.AttrSensitivePaths) }
  fmt.Println("RES",tag,s) }
 f:=func(b string)string{ return "foo = \"x\"\nbar = \""+b+"\"" }
 run("a set block","set {\n"+f("1")+"\n}","set {\n"+f("2")+"\n}",""); run("a set block two","set {\n"+f("1")+"\n}\nset {\nfoo=\"y\"\n}","set {\n"+f("1")+"\n}","")
 run("a set attr","sets=[{foo=\"x\",bar=\"1\"}]","sets=[{foo=\"x\",bar=\"2\"}]",""); run("a set in list","deep {\ninner {\n"+f("1")+"\n}\n}","deep {\ninner {\n"+f("2")+"\n}\n}",""); run("a list in set","setdeep {\ninner {\n"+f("1")+"\n}\n}","setdeep {\ninner {\n"+f("2")+"\n}\n}",""); run("a set attr in list attr","objdeep=[{in=[{foo=\"x\"}]}]","objdeep=[{in=[{foo=\"y\"}]}]","")
 for _,n:=range []string{"list","map \"k\"","single","plain"} { run("b "+n,n+" {\n"+f("1")+"\n}",n+" {\n"+f("2")+"\n}","") }
 run("b lists","lists=[{foo=\"x\",bar=\"1\"}]","lists=[{foo=\"x\",bar=\"2\"}]",""); run("b maps","maps={k={foo=\"x\",bar=\"1\"}}","maps={k={foo=\"x\",bar=\"2\"}}",""); run("b one","one={foo=\"x\",bar=\"1\"}","one={foo=\"x\",bar=\"2\"}",""); run("b plainset","plainset=[{foo=\"x\"}]","plainset=[{foo=\"y\"}]",""); run("b none","","top=\"t\"",""); run("b top","top=\"t\"","top=\"u\"",""); run("b empty sets","sets=[]","sets=null","")
 run("b output of set needs sensitive","set {\n"+f("1")+"\n}","","output \"o\" {\nvalue = test_object.a.set\n}\n"); run("b output of element","set {\n"+f("1")+"\n}","","output \"o\" {\nvalue = [for s in test_object.a.set : s.foo]\n}\n"); run("c output of plain part of element","set {\n"+f("1")+"\n}","","output \"o\" {\nvalue = [for s in test_object.a.set : s.bar]\n}\n")
}
P
go test ./internal/terraform -v -run 'TestZZ$' -count=1 2>&1 | grep -E "RES|zz_test|FAIL|panic" | cut -c1-900
