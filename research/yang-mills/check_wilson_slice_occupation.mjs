// Exact compact finite-group control, actual 4D Wilson thin torus: 3 spatial periods 1.
// S3 permutation representation; temporal extent 4. Not a continuum/gauge-simple proof.
const ck=(x,m)=>{if(!x)throw Error(m)};
const eq=(a,b,m)=>ck(a===b,m+" "+a+" != "+b);
const perms=[[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]];
const index=p=>perms.findIndex(q=>q.every((v,i)=>v===p[i]));
const mul=perms.map(p=>perms.map(q=>index(q.map(i=>p[i]))));
const inv=mul.map(r=>r.indexOf(0));
const tr=perms.map(p=>p.filter((v,i)=>i===v).length);
const sign=perms.map(p=>(p[0]>p[1])+(p[0]>p[2])+(p[1]>p[2])).map(n=>n%2?-1:1);
const cj=(h,g)=>mul[mul[h][g]][inv[h]];
const comm=(g,h)=>mul[mul[mul[g][h]][inv[g]]][inv[h]];
const xs=Array.from({length:216},(_,i)=>[Math.floor(i/36),Math.floor(i/6)%6,i%6]);
const ix=x=>x[0]*36+x[1]*6+x[2];
const sp=xs.map(x=>tr[comm(x[0],x[1])]+tr[comm(x[0],x[2])]+tr[comm(x[1],x[2])]);
const reps=[], orbit=Array(216).fill(-1), classes=[];
for(let a=0;a<216;a++){if(orbit[a]>=0)continue;const ns=[...new Set(perms.map((_,h)=>ix(xs[a].map(g=>cj(h,g)))))];reps.push(a);classes.push(ns);for(const b of ns)orbit[b]=reps.length-1;}
const z=4n, sqrtz=2n, n=reps.length;
const m=sp.map(s=>sqrtz**BigInt(s));
const mat=()=>Array.from({length:n},()=>Array(n).fill(0n));
const K=mat(), dK2=mat(), temporal=mat(), dtemporal=mat(), single=mat();
let entries=0, noncommute=0, charChecks=0;
// w(g)=z^(tr(g)-3). 6z^3 times Fourier eigenvalues for trivial/standard/sign.
// d/dlog z uses numerator of same denominator, with -3 correction.
const co=[z**3n+3n*z+2n,z**3n-1n,z**3n-3n*z+2n];
const dc=[-6n*z-6n,3n,6n*z-6n];
for(let g=0;g<6;g++){
 const chars=[1n,BigInt(tr[g]-1),BigInt(sign[g])], dim=[1n,2n,1n];
 const val=co.reduce((s,c,i)=>s+c*chars[i]*dim[i],0n);
 const dv=dc.reduce((s,c,i)=>s+c*chars[i]*dim[i],0n);
 eq(val,6n*z**BigInt(tr[g]),"Fourier w");
 eq(dv,BigInt(tr[g]-3)*val,"Fourier derivative");charChecks+=2;
}
for(let i=0;i<n;i++){
 const a=reps[i],x=xs[a];
 for(let b=0;b<216;b++){
  const j=orbit[b],y=xs[b];
  let sum=0n,dsum=0n,check=0n,dcCheck=0n;
  for(let h=0;h<6;h++){
   let t=0,t2=0;
   for(let e=0;e<3;e++){
    t+=tr[mul[x[e]][inv[cj(h,y[e])]]];
    t2+=tr[mul[mul[mul[x[e]][h]][inv[y[e]]]][inv[h]]];
   }
   eq(t,t2,"temporal plaquette orientation");
   const ww=z**BigInt(t);sum+=ww;dsum+=BigInt(t-9)*ww;
   const direct=m[a]*m[b]*z**BigInt(t2);
   // two times logarithmic derivative of the original normalized-weight numerator,
   // including half spatial weights and all six per-step exp(-beta) factors.
   check+=direct;dcCheck+=BigInt(sp[a]+sp[b]+2*t2-36)*direct;entries++;
  }
  const km=m[a]*m[b]*sum,dk=m[a]*m[b]*(2n*dsum+BigInt(sp[a]+sp[b]-18)*sum);
  eq(km,check,"direct kernel");eq(dk,dcCheck,"signed derivative");
  K[i][j]+=km;dK2[i][j]+=dk;temporal[i][j]+=sum;dtemporal[i][j]+=dsum;
  const t=x.reduce((s,g,e)=>s+tr[mul[g][inv[y[e]]]],0);
  single[i][j]+=6n*m[a]*m[b]*z**BigInt(t);
  if(sp[a]!==sp[b]&&km>0n)noncommute++;
 }
}
for(let i=0;i<n;i++)for(let j=0;j<n;j++){
 eq(K[i][j],single[i][j],"gauge average/holonomy-free on invariant subspace");
 eq(BigInt(classes[i].length)*K[i][j],BigInt(classes[j].length)*K[j][i],"weighted Hermitian");
 eq(BigInt(classes[i].length)*dK2[i][j],BigInt(classes[j].length)*dK2[j][i],"weighted derivative Hermitian");
}
// Positive definite weighted Gram via exact fraction-free symmetric elimination.
const A=K.map((row,i)=>row.map(v=>v*BigInt(classes[i].length)));
let prev=1n;for(let k=0;k<n;k++){const pivot=A[k][k];ck(pivot>0n,"nonpositive pivot");for(let i=k+1;i<n;i++)for(let j=k+1;j<n;j++){const numer=pivot*A[i][j]-A[i][k]*A[k][j];eq(numer%prev,0n,"Bareiss integral");A[i][j]=numer/prev;}prev=pivot;}
const mm=(a,b)=>a.map((row,i)=>b[0].map((_,j)=>row.reduce((s,v,k)=>s+v*b[k][j],0n)));
const trace=a=>a.reduce((s,row,i)=>s+row[i],0n), add=(a,b)=>a.map((r,i)=>r.map((v,j)=>v+b[i][j]));
const K2=mm(K,K), K3=mm(K2,K), K4=mm(K2,K2);
// Compare cycling derivative with product rule, and a noncommuting trace insertion.
let product=mat();for(let i=0;i<4;i++){const ops=Array(4).fill(K);ops[i]=dK2;product=add(product,ops.reduce(mm));}
eq(trace(product),4n*trace(mm(dK2,K3)),"partition derivative");
// Direct sum over four gauge-orbit slices, same original normalization factor cancels.
let Z4=0n,D4=0n; // independent cyclic product rule via exact summation
for(let i=0;i<n;i++)for(let j=0;j<n;j++)for(let k=0;k<n;k++)for(let l=0;l<n;l++){
 const u=K[i][j]*K[j][k]*K[k][l]*K[l][i];Z4+=u;
 D4+=dK2[i][j]*K[j][k]*K[k][l]*K[l][i];
}
eq(Z4,trace(K4),"partition direct four-slice");eq(4n*D4,trace(product),"derivative direct four-slice");
// Noncommuting scalar trace insertion M_F, and reflected source numerator.
const f=reps.map(i=>BigInt(tr[xs[i][0]]));const F=K.map((r,i)=>r.map((_,j)=>i===j?f[i]:0n));
const R=trace(mm(mm(mm(F,K2),F),K2));
let Rdirect=0n;
for(let i=0;i<n;i++)for(let j=0;j<n;j++)Rdirect+=f[i]*K2[i][j]*f[j]*K2[j][i];
eq(R,Rdirect,"reflected trace-source");
console.log({verdict:"PASS",gaugeOrbits:n,states:216,temporalPlaquetteChecks:entries,fourSlicePaths:n**4,characterChecks:charChecks,spatialTemporalNoncommuting:noncommute,positivePivots:n,Z4Numerator:Z4.toString(),R2Numerator:R.toString()});
// Full periodic trace-bank R(t), t=0..4, and its normalized signed three-return
// derivative, independent cyclic path accumulation and product-rule differentiation.
const identity=mat().map((row,i)=>row.map((_,j)=>i===j?1n:0n));
const powers=[identity,K,K2,K3,K4], slopes=[mat(),dK2];
for(let t=2;t<=4;t++)slopes[t]=add(mm(slopes[t-1],K),mm(powers[t-1],dK2));
const Rn=[],Rd=[],RnDirect=Array(5).fill(0n),RdDirect=Array(5).fill(0n);
for(let t=0;t<=4;t++){
 Rn[t]=trace(mm(mm(mm(F,powers[t]),F),powers[4-t]));
 Rd[t]=trace(add(mm(mm(mm(F,slopes[t]),F),powers[4-t]),mm(mm(mm(F,powers[t]),F),slopes[4-t])));
}
for(let i=0;i<n;i++)for(let j=0;j<n;j++)for(let k=0;k<n;k++)for(let l=0;l<n;l++){
 const w=K[i][j]*K[j][k]*K[k][l]*K[l][i];
 const dw=dK2[i][j]*K[j][k]*K[k][l]*K[l][i]+K[i][j]*dK2[j][k]*K[k][l]*K[l][i]+K[i][j]*K[j][k]*dK2[k][l]*K[l][i]+K[i][j]*K[j][k]*K[k][l]*dK2[l][i];
 const path=[i,j,k,l,i];for(let t=0;t<=4;t++){const a=f[i]*f[path[t]];RnDirect[t]+=a*w;RdDirect[t]+=a*dw;}
}
for(let t=0;t<=4;t++){eq(Rn[t],RnDirect[t],"trace bank all lags");eq(Rd[t],RdDirect[t],"trace bank derivative all lags");}
const signed=3n*Rn[0]-7n*Rn[1]+4n*Rn[2]; // q=3/4; 4 times signed residual
const signedD=3n*Rd[0]-7n*Rd[1]+4n*Rd[2];
const boundNum=signedD*Z4-signed*trace(product); // 8 Z^2 times log-z derivative of signed normalized residual
const direct=(3n*RdDirect[0]-7n*RdDirect[1]+4n*RdDirect[2])*Z4-(3n*RnDirect[0]-7n*RnDirect[1]+4n*RnDirect[2])*(4n*D4);
eq(boundNum,direct,"normalized signed endpoint derivative");
console.log({signedResidualNumerator:signed.toString(),signedDerivativeNumerator:boundNum.toString(),traceBankChecks:10,normalizedSignedDerivative:"PASS"});
