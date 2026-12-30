// Exact ambient Coxeter compatibility, all 16 quotient triples.
// build: g++ -O3 -std=c++17 ambient_coxeter_scan.cpp -o /tmp/ambient_coxeter_scan
// run: /tmp/ambient_coxeter_scan </tmp/h-ambient-coxeter-input.txt
#include <array>
#include <cstdint>
#include <iostream>
#include <vector>
#include <map>
#include <cassert>
using U=uint64_t;
using Mat=std::array<U,35>;
using Bits=std::array<U,4>;
Mat mul(const Mat&a,const Mat&b){Mat c{};for(int i=0;i<35;i++){U x=a[i],z=0;while(x){int j=__builtin_ctzll(x);x&=x-1;z^=b[j];}c[i]=z;}return c;}
bool rel(const Mat&a,const Mat&b,bool commute){auto ab=mul(a,b),ba=mul(b,a);return commute?ab==ba:mul(ab,ab)==ba;}
using Pair=std::array<int,3>;
using Graph=std::array<Bits,256>;
int main(){
 std::array<std::array<int,3>,16> triples;for(auto&t:triples)for(int& j:t)std::cin>>j;
 std::array<std::array<std::array<Mat,256>,8>,3> G;
 for(auto&g:G)for(auto&a:g)for(auto&m:a)for(U&r:m){std::cin>>r;assert(r<(1ull<<35));}
 assert(std::cin);
 std::map<Pair,Graph> graphs;std::map<Pair,U> counts;
 auto graph=[&](int kind,int a,int b)->const Graph& {
   Pair key{kind,a,b};auto it=graphs.find(key);if(it!=graphs.end())return it->second;
   int u=kind==1?1:0,v=kind==0?1:2;Graph out{};U n=0;
   for(int i=0;i<256;i++)for(int j=0;j<256;j++)if(rel(G[u][a][i],G[v][b][j],kind==2)){out[i][j/64]|=1ull<<(j%64);n++;}
   counts[key]=n;return graphs.emplace(key,out).first->second;
 };
 U total=0;bool any=false;
 std::cout<<"{\"triples\":[";
 for(int t=0;t<16;t++){
   auto [a,b,c]=triples[t];auto&ab=graph(0,a,b);auto&bc=graph(1,b,c);auto&ac=graph(2,a,c);
   U n=0;int x=-1,y=-1,z=-1;
   for(int i=0;i<256;i++)for(int j=0;j<256;j++)if(ab[i][j/64]>>(j%64)&1ull){
     for(int k=0;k<4;k++){U w=ac[i][k]&bc[j][k];n+=__builtin_popcountll(w);if(w&&x<0){x=i;y=j;z=64*k+__builtin_ctzll(w);}}
   }
   total+=n;if(t)std::cout<<",";
   std::cout<<"{\"actions\":["<<a<<","<<b<<","<<c<<"],\"pair_counts\":["<<counts[{0,a,b}]<<","<<counts[{1,b,c}]<<","<<counts[{2,a,c}]<<"],\"count\":"<<n;
   if(x>=0){std::cout<<",\"indices\":["<<x<<","<<y<<","<<z<<"]";if(!any){any=true;std::cout<<",\"witness\":[";int ix[3]={x,y,z};int acs[3]={a,b,c};for(int g=0;g<3;g++){if(g)std::cout<<",";std::cout<<"[";for(int i=0;i<35;i++){if(i)std::cout<<",";std::cout<<G[g][acs[g]][ix[g]][i];}std::cout<<"]";}std::cout<<"]";}}
   std::cout<<"}"<<std::flush;
 }
 std::cout<<"],\"coherent_triples\":"<<total<<"}\n";
}
