ant dist > /tmp/ant 2>&1 || tail -20 /tmp/ant; J=/testbed/dist/lombok.jar; ECJ=$(find lib/ecj8 -name '*.jar' | head -1); RT=$(find lib/openjdk8_rt.jar -name '*.jar' 2>/dev/null | head -1); [ -z "$RT" ] && RT=lib/openjdk8_rt.jar
H='import lombok.experimental.SuperBuilder; import lombok.*; import java.util.*;'
t(){ n="$1"; rm -rf /tmp/k; mkdir -p /tmp/k/o /tmp/k/e; printf "%s\n%s\n" "$H" "$2" > /tmp/k/T.java; javac -proc:none -version >/dev/null 2>&1; javac -nowarn -cp $J -processorpath $J -d /tmp/k/o /tmp/k/T.java > /tmp/k/l 2>&1; r=$?; e="$(grep -m1 'error:' /tmp/k/l | sed 's/.*error: //')"; run=""; [ $r = 0 ] && [ -n "$3" ] && run="run=$(java -cp /tmp/k/o T 2>&1 | head -2 | tr '\n' ' ')"; java -javaagent:$J=ECJ -jar $ECJ -bootclasspath $RT -cp $J -source 1.8 -target 1.8 -nowarn -proc:none -d /tmp/k/e /tmp/k/T.java > /tmp/k/l2 2>&1; r2=$?; sig=$(java -version >/dev/null 2>&1; for c in $(ls /tmp/k/o | grep 'Builder.class'); do javap -cp /tmp/k/o "${c%.class}" 2>/dev/null | sed -n 2p; done | md5sum | cut -c1-8); echo "RES $n | javac rc=$r $e $run | ecj rc=$r2 $(grep -m1 -A3 ERROR /tmp/k/l2 | tail -1 | cut -c1-110) | sig=$sig"; }
M='public class T { public static void main(String[] a){ System.out.println('
t "a A extends B" "@SuperBuilder class A extends B {} @SuperBuilder @Getter class B { private final int a; } $M A.builder().a(3).build().getA()); } }" 1
t "a A extends C" "@SuperBuilder class A extends C {} @SuperBuilder @Getter class C { private final int a; } $M A.builder().a(4).build().getA()); } }" 1
t "a A extends B extends C" "@SuperBuilder class A extends B { int z; } @SuperBuilder class B extends C { int y; } @SuperBuilder @Getter class C { private final int a; } $M A.builder().a(4).y(1).z(2).build().getA()); } }" 1
t "a toBuilder" "@SuperBuilder(toBuilder=true) class A extends B { int q; } @SuperBuilder(toBuilder=true) @Getter class B { private final int a; } $M A.builder().a(4).build().toBuilder().q(2).build().getA()); } }" 1
t "b plain" "@SuperBuilder class A extends P { String s; } @SuperBuilder @Getter class P { private final int a; } $M A.builder().a(5).s(\"x\").build().getA()); } }" 1
t "b class named B" "@SuperBuilder class B extends P { String s; } @SuperBuilder @Getter class P { int a; } $M B.builder().a(5).s(\"x\").build().getA()); } }" 1
t "b class named C, field B" "class B {} @SuperBuilder @Getter class C extends P { B b; } @SuperBuilder @Getter class P { int a; } $M C.builder().a(5).b(new B()).build().getA()); } }" 1
t "b type params B C" "@SuperBuilder @Getter class A<B, C> extends P { B b; C c; } @SuperBuilder @Getter class P { int a; } $M A.<Integer,String>builder().a(5).b(6).build().getB()); } }" 1
t "b generic super" "@SuperBuilder @Getter class A extends P<String> { int z; } @SuperBuilder @Getter class P<T> { T a; } $M A.builder().a(\"k\").z(6).build().getA()); } }" 1
t "b qualified super" "@SuperBuilder class A extends O.In { int z; } class O { @SuperBuilder @Getter static class In { int a; } } $M A.builder().a(7).build().getA()); } }" 1
t "b singular default" "@SuperBuilder @Getter class A extends P { @Singular List<String> xs; @Builder.Default int d = 9; } @SuperBuilder class P { int a; } $M A.builder().a(7).x(\"q\").build().getD()); } }" 1
t "b no extends" "@SuperBuilder @Getter class A { int z; } $M A.builder().z(7).build().getZ()); } }" 1
t "b abstract" "@SuperBuilder class A extends P { int z; } @SuperBuilder @Getter abstract class P { int a; } $M A.builder().a(7).build().getA()); } }" 1
t "b implements" "interface I {} @SuperBuilder class A extends P implements I { int z; } @SuperBuilder @Getter class P { int a; } $M A.builder().a(7).build().getA()); } }" 1
t "c qualified B.In" "@SuperBuilder class A extends B.In { int z; } class B { @SuperBuilder @Getter static class In { int a; } } $M A.builder().a(7).build().getA()); } }" 1
t "c generic B<String>" "@SuperBuilder class A extends B<String> { int z; } @SuperBuilder @Getter class B<T> { T a; } $M A.builder().a(\"g\").build().getA()); } }" 1
t "c type argument B" "class B {} @SuperBuilder class A extends P<B> { int z; } @SuperBuilder @Getter class P<T> { T a; } $M A.builder().a(new B()).build().getA() != null); } }" 1
t "c implements B" "interface B {} @SuperBuilder class A extends P implements B { int z; } @SuperBuilder @Getter class P { int a; } $M A.builder().a(7).build().getA()); } }" 1
ls test/transform/resource/before/*SuperBuilder*.java | while read f; do o=$(java -jar $J delombok -p -f suppressWarnings:skip $f 2>&1 | grep -v "^// Generated" | md5sum | cut -c1-10); echo "RES b delombok $(basename $f) $o"; done
