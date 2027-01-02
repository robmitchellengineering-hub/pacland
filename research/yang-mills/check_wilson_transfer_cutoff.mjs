// Exact S3 thin four-dimensional periodic Wilson transfer, no floating arithmetic.
// Full continuous-group proof is in WILSON-TRANSFER-CUTOFF-JAN02.md.
const assert=(b,m)=>{if(!b)throw Error(m)};
const perms=[[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]];
const mul=(i,j)=>perms.findIndex(p=>p.every((v,k)=>v===perms[i][perms[j][k]]));
const inv=i=>perms.findIndex((_,j)=>mul(i,j)===0);
const conj=(h,g)=>mul(mul(h,g),inv(h));
const fixed=i=>perms[i].filter((v,k)=>v===k).length;
const comm=(a,b)=>mul(mul(mul(a,b),inv(a)),inv(b));
const X=[];for(let a=0;a<6;a++)for(let b=0;b<6;b++)for(let c=0;c<6;c++)X.push([a,b,c]);
const key=x=>x.join(""); const orbitMap=new Map();
for(const x of X){const k=[...Array(6)].map((_,h)=>key(x.map(g=>conj(h,g)))).sort()[0];if(!orbitMap.has(k))orbitMap.set(k,[]);orbitMap.get(k).push(x)}
const O=[...orbitMap.values()], n=O.length;assert(n===49,"orbit count");
// beta=3, x=beta(1+t)=3+fixed. Common 24! multiplies both cutoffs.
const N=20,H=24;
const fac=[1n];for(let k=1;k<=H;k++)fac.push(fac.at(-1)*BigInt(k));
const poly=(x,k)=>{let a=0n;for(let j=0;j<=k;j++)a+=BigInt(x)**BigInt(j)*(fac[H]/fac[j]);return a};
const L=perms.map((_,i)=>poly(3+fixed(i),N)), U=perms.map((_,i)=>poly(3+fixed(i),H)), B=U.map((v,i)=>v-L[i]);
let en=1n,ed=1n,z=1n,w=1n;for(let j=1;j<=N+1;j++){z*=6n;w*=BigInt(N+2-j);if(z*ed<en*w){en=z;ed=w}}
for(let i=0;i<6;i++)assert(B[i]*ed<=U[i]*en,"single tail");
const matrices=Array.from({length:8},()=>Array.from({length:n},()=>Array(n).fill(0n)));
const small=Array.from({length:n},()=>Array(n).fill(0n));
let comparisons=0;
for(let i=0;i<n;i++)for(let j=0;j<n;j++)for(const y of O[j]){
  const x=O[i][0], g=x.map((a,k)=>mul(a,inv(y[k])));
  small[i][j]+=g.reduce((p,v)=>p*L[v],1n);
  for(let mask=0;mask<8;mask++)matrices[mask][i][j]+=g.reduce((p,v,k)=>p*(mask>>k&1?B[v]:U[v]),1n);
  comparisons++;
}
const full=matrices[0];
let kernelChecks=0,psdChecks=0;
function gram(A){return A.map((r,i)=>r.map(v=>v*BigInt(O[i].length)))}
function psd(A){
  A=A.map(r=>r.slice());let d=1n,r=0;
  for(let i=0;i<A.length;i++){
    for(let j=i;j<A.length;j++)assert(A[i][j]===A[j][i],"symmetry");
    let p=A[i][i]; assert(p>=0n,"negative pivot");
    if(p===0n){for(let j=i+1;j<A.length;j++)assert(A[i][j]===0n,"zero pivot row");continue}
    for(let j=i+1;j<A.length;j++)for(let k=j;k<A.length;k++){
      const s=p*A[j][k]-A[i][j]*A[i][k];assert(s%d===0n,"Bareiss exact division");A[j][k]=A[k][j]=s/d;
    } d=p;r++;
  }
  psdChecks++;return r
}
let ranks=[];
for(let mask=0;mask<8;mask++){
  const m=mask.toString(2).replace(/0/g,"").length,A=matrices[mask];
  for(let i=0;i<n;i++)for(let j=0;j<n;j++){assert(A[i][j]*ed**BigInt(m)<=full[i][j]*en**BigInt(m),"joint tail kernel");kernelChecks++}
  ranks.push(psd(gram(A)));
}
psd(gram(small));psd(gram(full.map((r,i)=>r.map((v,j)=>v-small[i][j]))));
const matmul=(A,C)=>A.map((r,i)=>C[0].map((_,j)=>r.reduce((s,v,k)=>s+v*C[k][j],0n)));
const W=(x,p)=>[[0,1],[0,2],[1,2]].reduce((a,[i,j])=>a*p[comm(x[i],x[j])],1n);
const transfer=(A,p)=>A.map(r=>r.map((v,j)=>v*W(O[j][0],p)));
const ff=O.map(o=>BigInt(fixed(comm(o[0][0],o[0][1]))-fixed(comm(o[0][0],o[0][2])))); // |F|<=3, gauge invariant
const trace=A=>A.reduce((s,r,i)=>s+r[i],0n);
const bank=K=>{const I=Array.from({length:n},(_,i)=>Array.from({length:n},(_,j)=>BigInt(i===j)));let P=[I,K];for(let k=2;k<=4;k++)P.push(matmul(P.at(-1),K));
 const Z=trace(P[4]),R=[0,1,2].map(t=>P[t].reduce((s,r,i)=>s+r.reduce((u,v,j)=>u+ff[i]*ff[j]*v*P[4-t][j][i],0n),0n));
 return {Z,R,D:3n*R[0]-7n*R[1]+4n*R[2]};};
const a=bank(transfer(full,U)),b=bank(transfer(small,L));
const abs=x=>x<0n?-x:x;assert(a.Z>=b.Z&&b.Z>0n,"partition");
const dn=24n*en; // 6 faces/step times 4 steps
assert((a.Z-b.Z)*ed<=dn*a.Z,"partition relative");
for(let t=0;t<3;t++)assert(abs(a.R[t]*b.Z-b.R[t]*a.Z)*ed<=18n*dn*a.Z*b.Z,"normalized lag");
assert(abs(a.D*b.Z-b.D*a.Z)*ed<=252n*dn*a.Z*b.Z,"signed defect, integer coeffs |3|+|7|+|4|=14");
console.log(JSON.stringify({states:X.length,orbits:n,temporalTerms:comparisons,kernelChecks,psdChecks,ranks,cutoff:N,reference:H,tailBound:en+"/"+ed,normalizedLags:3,signedDefect:1,result:"PASS"}));
