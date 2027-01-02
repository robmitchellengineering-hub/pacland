// Rectangular site-fold geometry + signed temporal/spatial mark identities.
// Exact BigInt tests; all-compact-group long-cylinder proof is in adjacent MD.
const A=(b,m)=>{if(!b)throw Error(m)};
const mod=(x,L)=>((x%L)+L)%L;
const dirs=[];for(let a=0;a<4;a++)for(let b=a+1;b<4;b++)dirs.push([a,b]);
let geometry=0,grid=0,patterns=0;
for(const Ls of [[4,8,12,20],[8,4,16,12],[4,4,4,48],[12,20,4,8]]){
 const V=Ls.reduce((a,b)=>a*b,1);let product=1;for(let j=0;j<4;j++)product*=Ls[j]/4;A(product===V/256,"rectangular fill volume");
 for(const d of dirs)for(let j=0;j<4;j++){
  const L=Ls[j],n=L/4,parallel=d.includes(j),stride=parallel?1:2;
  for(let o=0;o<L;o++){
   const coords=new Set(Array.from({length:n},(_,i)=>mod(o+stride*i,L)));A(coords.size===n,"grid injective");grid++;
   for(let k=0;k+1<n;k++){
    const p=mod(o+stride*k+1,L);
    const ref=x=>mod(2*p-x-(parallel?1:0),L);
    const dist=x=>mod(p-x,L);
    const inMinus=x=>parallel?dist(x)>0&&dist(x)<=L/2:dist(x)<=L/2;
    for(let i=0;i<=k;i++){const x=mod(o+stride*i,L);A(inMinus(x),"old filled layer lost");geometry++}
    const x=mod(o+stride*k,L);A(ref(x)===mod(o+stride*(k+1),L),"new layer incorrect");geometry++;
    A(ref(ref(x))===x,"reflection involution");
   }
  }
  for(let p=0;p<L;p++)for(let mask=0;mask<7;mask++){
   const S=new Set(Array.from({length:L},(_,x)=>x).filter(x=>((x*x+3*x+mask*7+p)%11)<(mask+2)));
   let C=new Set(),D=new Set();
   for(const x of S){const y=mod(2*p-x-(parallel?1:0),L), dist=mod(p-x,L);
     const wall=!parallel&&(dist===0||dist===L/2);
     if(wall|| (dist>0&&dist<=L/2)){C.add(x);C.add(y)}
     if(wall||!(dist>0&&dist<=L/2)){D.add(x);D.add(y)}
   }
   A(C.size+D.size===2*S.size,"fold counts");patterns++;
  }
 }
}
// Nonabelian S3 three-loop slice.
const perms=[[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]];
const mul=(i,j)=>perms.findIndex(p=>p.every((v,k)=>v===perms[i][perms[j][k]]));
const inv=i=>perms.findIndex((_,j)=>mul(i,j)===0);
const conj=(h,g)=>mul(mul(h,g),inv(h));
const fix=i=>perms[i].filter((v,k)=>v===k).length;
const comm=(a,b)=>mul(mul(mul(a,b),inv(a)),inv(b));
const X=[];for(let a=0;a<6;a++)for(let b=0;b<6;b++)for(let c=0;c<6;c++)X.push([a,b,c]);
const orbit=new Map(),key=x=>x.join("");for(const x of X){const k=[...Array(6)].map((_,h)=>key(x.map(g=>conj(h,g)))).sort()[0];if(!orbit.has(k))orbit.set(k,[]);orbit.get(k).push(x)}
const O=[...orbit.values()],n=O.length;A(n===49,"orbits");
const N=10,F=[1n];for(let j=1;j<=N;j++)F.push(F.at(-1)*BigInt(j));
const den=2n**BigInt(N+6)*3n**6n*F[N];
let polynomialChecks=0;
const pol=(g,a,b)=>{
 const x=BigInt(3+fix(g));let v=0n,w=0n;
 for(let k=0;k<=N;k++){
  const p=BigInt(Math.max(k-6,0)),q=BigInt(Math.max(6-k,0));
  const num=den*x**BigInt(k)*a**p*b**q,div=F[k]*b**p*a**q;A(num%div===0n,"scaling");v+=num/div;
  const num2=den*(a*x)**BigInt(k)*b**6n,div2=F[k]*b**BigInt(k)*a**6n;A(num2%div2===0n,"scaled argument");w+=num2/div2;
 }
 A(v===w,"centered mark identity");polynomialChecks++;return v;
};
const marks=[[1n,2n],[3n,2n],[1n,1n]], ps=marks.map(([a,b])=>perms.map((_,i)=>pol(i,a,b)));
const normal=ps[2];const Q=(x,y)=>x.reduce((v,a,k)=>v*ps[k][mul(a,inv(y[k]))],1n);
const U=(x,y)=>x.reduce((v,a,k)=>v*normal[mul(a,inv(y[k]))],1n);
const avg=(fn,x,y)=>[...Array(6)].reduce((v,_,h)=>v+fn(x,y.map(g=>conj(h,g))),0n);
const matrices=[Q,U].map(fn=>O.map(o=>O.map(p=>p.reduce((s,y)=>s+fn(o[0],y),0n))));
function psd(M){
 let d=1n,r=0;
 M=M.map((row,i)=>row.map(v=>v*BigInt(O[i].length)));
 for(let i=0;i<n;i++){
  for(let j=i;j<n;j++)A(M[i][j]===M[j][i],"symmetric quotient");
  const p=M[i][i];A(p>0n,"positive mark pivot");
  for(let j=i+1;j<n;j++)for(let k=j;k<n;k++){const v=p*M[j][k]-M[i][j]*M[i][k];A(v%d===0n,"exact pivot");M[j][k]=M[k][j]=v/d}
  d=p;r++;
 }return r;
}
const ranks=matrices.map(psd);
const W=x=>[[0,1],[0,2],[1,2]].reduce((v,[i,j])=>v*normal[comm(x[i],x[j])],1n);
const D=x=>BigInt(1+3-fix(comm(x[0],x[1]))); // arbitrary positive rational spatial mark
let traceChecks=0,directTerms=0;
for(let m=0;m<2;m++)for(let tilt=0;tilt<2;tilt++){
 const fn=m?U:Q,M=matrices[m],w=x=>W(x)*(tilt?D(x)**2n:1n);
 let fromOrbit=0n,fromFull=0n;
 for(let i=0;i<n;i++)for(let j=0;j<n;j++)fromOrbit+=M[i][j]*M[j][i]*w(O[i][0])*w(O[j][0]);
 // Orbit membership collapses one full sum; explicit temporal group average otherwise.
 for(const x of X)for(const y of X){fromFull+=avg(fn,x,y)*avg(fn,y,x)*w(x)*w(y);directTerms++}
 A(fromFull===36n*fromOrbit,"repeated transfer trace / spatial mark");traceChecks++;
}
console.log(JSON.stringify({geometry,grid,patterns,polynomialChecks,states:X.length,orbits:n,ranks,traceChecks,directTerms,result:"PASS"}));
