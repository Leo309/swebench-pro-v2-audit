cat > /tmp/a.cc <<'P'
#define FMT_HEADER_ONLY
#include "fmt/ranges.h"
#include <vector>
#include <string>
#include <list>
#include <array>
#include <map>
#include <set>
#include <deque>
#include <cstdio>
template<class...A> void p(const char*n,const char*f,const A&...a){ std::string s; try{ s=fmt::vformat(f,fmt::make_format_args(a...)); }catch(const std::exception&e){ s=std::string("ERR ")+e.what(); } std::printf("RES %s %s |%s|\n",n,f,s.c_str()); }
int main(){ using V=std::vector<char>; V h{'H','\t','l','l','o'}, q{'a','"','\\','\n'}, e; std::vector<int> v{1,255}; std::vector<V> n{{'a','b'},{'c'}}; std::vector<std::string> s{"x","y\""};
 p("a","{:s}",h); p("a","{:?s}",h);
 for(auto f:{"{}","{:n}","{::}","{:n:}","{::d}","{:n:d}"}) p("b",f,h);
 for(auto f:{"{}","{:n}","{::#x}","{:n:#x}"}) p("b",f,v);
 for(auto f:{"{}","{:n}","{:n:n}","{::n}","{:::d}"}) p("b",f,n);
 for(auto f:{"{}","{:n}","{::}","{::>4}"}) p("b",f,s);
 std::set<char> sc{'a','b'}; std::map<char,int> m{{'k',1}}; p("b","{}",sc); p("b","{:n}",sc); p("b","{}",m); p("b","{:n}",m); p("b","{}",std::make_tuple(1,'c',"z")); p("b","{}",fmt::join(v,"-"));p("b","{}",std::string("t"));
 p("c","{:s}",v); p("c","{:?}",h); p("c","{:sx}",h); p("c","{:?}",v); p("c","{:s}",s);
 std::list<char> l{'a','b'}; std::array<char,2> a{{'c','d'}}; std::deque<char> d{'e'};
 for(auto f:{"{:s}","{:?s}"}){ p("d",f,l); p("d",f,a); p("d",f,d); p("d",f,e); p("d",f,q); p("d",f,sc);} p("d","{::s}",n); p("d","{::?s}",n);
 }
P
cat > /tmp/b.cc <<'P'
#define FMT_HEADER_ONLY
#include "fmt/ranges.h"
#include <cstdio>
int main(){ std::vector<char> h{'H','\t','o'}; std::printf("RES e |%s|%s|%s|\n",fmt::format("{:s}",h).c_str(),fmt::format("{:?s}",h).c_str(),fmt::format("{}",h).c_str()); }
P
for s in 11 17 20; do g++ -std=c++$s -Wall -Wextra -Iinclude /tmp/a.cc -o /tmp/a 2>/tmp/err && /tmp/a > /tmp/o$s || { echo "compile $s failed"; head -5 /tmp/err; }; grep -c warning /tmp/err; done; cat /tmp/o20; cmp /tmp/o11 /tmp/o20; cmp /tmp/o17 /tmp/o20
g++ --version | head -1; g++ -std=c++20 -Iinclude /tmp/b.cc -o /tmp/b 2>/tmp/err && /tmp/b || { echo "RES e compile error"; grep error /tmp/err | head -3; }

cat > /tmp/w.cc <<'P'
#define FMT_HEADER_ONLY
#include "fmt/ranges.h"
#include "fmt/xchar.h"
#include <vector>
#include <string>
#include <cstdio>
int main(){ std::vector<wchar_t> w{L'a',L'\t'}; for(auto f:{L"{:s}",L"{:?s}",L"{}"}){ std::wstring o; try{ o=fmt::format(fmt::runtime(f),w); }catch(const std::exception&x){ o=L"ERR"; } std::printf("RES d wide |%ls|\n",o.c_str()); } }
P
g++ -std=c++17 -Iinclude /tmp/w.cc -o /tmp/w 2>/tmp/err && /tmp/w || { echo wide compile error; grep error /tmp/err | head -3; }
cat > /tmp/x.cc <<'P'
#define FMT_HEADER_ONLY
#include "fmt/ranges.h"
#include <vector>
#include <string>
#include <cstdio>
template<class...A> void p(const char*n,const char*f,const A&...a){ std::string s; try{ s=fmt::vformat(f,fmt::make_format_args(a...)); }catch(const std::exception&e){ s=std::string("ERR ")+e.what(); } std::printf("RES %s %s |%s|\n",n,f,s.c_str()); }
int main(){ std::vector<char> h{'a','\n'}; std::vector<unsigned char> u{65,66}; std::vector<bool> b{true,false}; std::vector<double> d{1.5}; 
 for(auto f:{"{}","{:n}","{:n:c}","{::c}","{::x}"}) p("b2",f,u); for(auto f:{"{}","{::d}"}) p("b2",f,b); for(auto f:{"{::.2f}","{:n:.1f}"}) p("b2",f,d);
 p("c2","{:ns}",h); p("c2","{:n?s}",h); p("c2","{:s:}",h); p("c2","{:s}",u);
 std::printf("RES b2 %s\n",fmt::format("{}|{:n}",h,h).c_str()); }
P
g++ -std=c++17 -Iinclude /tmp/x.cc -o /tmp/x 2>/tmp/err && /tmp/x || { echo x compile error; grep error /tmp/err | head -3; }
