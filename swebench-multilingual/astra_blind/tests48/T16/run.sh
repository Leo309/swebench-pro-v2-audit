mkdir -p /tmp/c; EP=$(find / -name 'error_prone_annotations*.jar' -not -path '/proc/*' 2>/dev/null | head -1); G=$(ls -d gson/target/generated-sources/*/ | head -3 | tr '\n' ' ')
javac -nowarn -cp "$EP" -d /tmp/c $(find gson/src/main/java $G -name '*.java' ! -name module-info.java) 2>&1 | grep -E "error" | head
cat > /tmp/M.java <<'P'
import com.google.gson.*; import com.google.gson.annotations.*; import com.google.gson.reflect.*; import com.google.gson.stream.*; import java.lang.reflect.*; import java.util.*; import java.io.*;
public class M { interface R { Object run() throws Exception; }
 static void t(String n, R r){ String s; try { s=String.valueOf(r.run()); } catch(Throwable e){ s="THROWS "+e.getClass().getSimpleName()+(n.startsWith("b")?" "+e.getMessage():""); } System.out.println("RES "+n+" "+s); }
 static class A<T> extends TypeAdapter<T> { public void write(JsonWriter w,T v) throws IOException { if(v==null) w.nullValue(); else w.value("A:"+v); } public T read(JsonReader r) throws IOException { r.skipValue(); return null; } }
 static JsonSerializer<Object> S=(o,ty,c)->new JsonPrimitive("S:"+o); static class P { int i=1; String s="x"; Object o=3; JsonElement e=new JsonPrimitive(4); List<String> l=Arrays.asList("q"); }
 static class J { @JsonAdapter(A.class) Object o="z"; @JsonAdapter(A.class) JsonElement e=new JsonPrimitive(1); }
 static class MyList extends ArrayList<String> {}
 public static void main(String[] a){
  Class<?>[] je={JsonElement.class,JsonObject.class,JsonArray.class,JsonPrimitive.class,JsonNull.class};
  t("a Object adapter",()->new GsonBuilder().registerTypeAdapter(Object.class,new A<Object>())); t("a Object serializer",()->new GsonBuilder().registerTypeAdapter(Object.class,S)); t("a Object deserializer",()->new GsonBuilder().registerTypeAdapter(Object.class,(JsonDeserializer<Object>)(j,ty,c)->null));
  for(Class<?> c:je){ t("a adapter "+c.getSimpleName(),()->new GsonBuilder().registerTypeAdapter(c,new A<Object>())); t("a hierarchy "+c.getSimpleName(),()->new GsonBuilder().registerTypeHierarchyAdapter(c,new A<Object>())); }
  t("b hierarchy Object",()->new GsonBuilder().registerTypeHierarchyAdapter(Object.class,S).create().toJson(new P()));
  Object[][] ty={{"String",String.class},{"int",int.class},{"Integer",Integer.class},{"P",P.class},{"List<String>",new TypeToken<List<String>>(){}.getType()},{"List<Object>",new TypeToken<List<Object>>(){}.getType()},{"List<JsonElement>",new TypeToken<List<JsonElement>>(){}.getType()},{"Object[]",Object[].class},{"JsonElement[]",JsonElement[].class},{"Map",new TypeToken<Map<String,Object>>(){}.getType()},{"Number",Number.class},{"MyList",MyList.class}};
  Object[] vals={"v",1,2,new P(),Arrays.asList("a"),Arrays.asList(1,"a"),Arrays.asList(new JsonPrimitive(1)),new Object[]{1},new JsonElement[]{JsonNull.INSTANCE},Collections.singletonMap("k",1),5,new MyList()};
  for(int i=0;i<ty.length;i++){ int k=i; Type x=(Type)ty[i][1]; for(Object ad:new Object[]{new A<Object>(),S}) { t("b adapter "+ty[i][0],()->new GsonBuilder().registerTypeAdapter(x,ad).create().toJson(vals[k],x)); } t("b P with "+ty[i][0],()->new GsonBuilder().registerTypeAdapter(x,S).create().toJson(new P())); }
  for(Class<?> c:new Class<?>[]{Number.class,Collection.class,CharSequence.class,Comparable.class,P.class,Iterable.class}) t("b hierarchy "+c.getSimpleName(),()->new GsonBuilder().registerTypeHierarchyAdapter(c,S).create().toJson(new P()));
  t("b instance creator",()->new GsonBuilder().registerTypeAdapter(P.class,(InstanceCreator<P>)x->new P()).create().fromJson("{i:5}",P.class).i);
  t("b null type",()->new GsonBuilder().registerTypeAdapter(null,S)); t("b null adapter",()->new GsonBuilder().registerTypeAdapter(String.class,null)); t("b wrong adapter",()->new GsonBuilder().registerTypeAdapter(String.class,"x")); t("b h null type",()->new GsonBuilder().registerTypeHierarchyAdapter(null,S)); t("b h wrong adapter",()->new GsonBuilder().registerTypeHierarchyAdapter(String.class,"x"));
  t("b factory Object",()->new GsonBuilder().registerTypeAdapterFactory(new TypeAdapterFactory(){ public <T> TypeAdapter<T> create(Gson g,TypeToken<T> x){ return x.getRawType()==Object.class?new A<T>():null; } }).create().toJson(new P()));
  t("b @JsonAdapter",()->new Gson().toJson(new J())); t("b default",()->new Gson().toJson(new P()));
  t("c instance creator Object",()->new GsonBuilder().registerTypeAdapter(Object.class,(InstanceCreator<Object>)x->1)); t("c instance creator JsonObject",()->new GsonBuilder().registerTypeAdapter(JsonObject.class,(InstanceCreator<Object>)x->1));
 } }
P
javac -nowarn -cp /tmp/c -d /tmp/m /tmp/M.java 2>&1 | grep -A3 error; java -cp /tmp/c:/tmp/m M
