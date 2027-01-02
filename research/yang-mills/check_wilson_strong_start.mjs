// Exact controls for volume-independent strong-coupling start on physical Wilson K.
// No continuum claim. Run node check_wilson_strong_start.mjs.
const check=(b,m)=>{if(!b)throw Error(m)};
const dimsList=[[3,3,3,4],[4,4,4,4],[3,4,5,6],[4,4,4,8]];
let linkChecks=0,distChecks=0,faceChecks=0;
for(const L of dimsList){
 const v=L.reduce((a,b)=>a*b,1),E=4*v;
 const coords=i=>{const x=[];for(const n of L){x.push(i%n);i=Math.floor(i/n)}return x};
 const ix=x=>x.reduceRight((s,a,j)=>a+L[j]*s,0);
 const move=(i,a)=>{const x=coords(i);x[a]=(x[a]+1)%L[a];return ix(x)};
 const incident=Array.from({length:E},()=>[]);
 for(let x=0;x<v;x++)for(let a=0;a<4;a++)for(let b=a+1;b<4;b++){
  const p=[4*x+a,4*move(x,a)+b,4*move(x,b)+a,4*x+b];
  check(new Set(p).size===4,"degenerate plaquette");
  for(const e of p)incident[e].push(p);faceChecks++;
 }
 const adj=incident.map((ps,e)=>ps.flatMap(p=>p.filter(f=>f!==e)));
 for(let e=0;e<E;e++){
   check(incident[e].length===6,"six faces per link");
   check(adj[e].length===18,"18 incidence row count");
   for(const f of adj[e]){const t=coords(Math.floor(e/4))[3],s=coords(Math.floor(f/4))[3];check(Math.min(Math.abs(t-s),L[3]-Math.abs(t-s))<=1,"time Lipschitz");}
   linkChecks++;
 }
 const q=[],d=Array(E).fill(-1);
 for(let x=0;x<v;x++)if(coords(x)[3]===0)for(let a=0;a<3;a++){const e=4*x+a;q.push(e);d[e]=0;}
 for(let i=0;i<q.length;i++)for(const f of adj[q[i]])if(d[f]<0){d[f]=d[q[i]]+1;q.push(f);}
 for(let e=0;e<E;e++){const t=coords(Math.floor(e/4))[3];check(d[e]>=Math.min(t,L[3]-t),"slice distance");distChecks++;}
}
// Every possible six-staple histogram for S3 permutation trace Wilson weight.
// The product conditional law is exact: z=(1001/1000)^2 and w(g)=z^(tr(g)-3).
const perms=[[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]];
const ix=p=>perms.findIndex(q=>q.every((v,i)=>v===p[i]));
const mul=perms.map(p=>perms.map(q=>ix(q.map(i=>p[i]))));
const tr=perms.map(p=>p.filter((v,i)=>i===v).length);
const num=1002001n,den=1000000n,pow=Array.from({length:19},(_,k)=>num**BigInt(k)*den**BigInt(18-k));
const banks=new Map();
function hist(prefix,left){if(prefix.length===5){const k=[...prefix,left];const w=perms.map((_,u)=>pow[k.reduce((s,c,h)=>s+c*tr[mul[u][h]],0)]);banks.set(k.join(","),{w,Z:w.reduce((a,b)=>a+b,0n),k});return;}for(let i=0;i<=left;i++)hist([...prefix,i],left-i);}
hist([],6);
const abs=x=>x<0n?-x:x;
let pairs=0,bestN=0n,bestD=1n;
for(const a of banks.values())for(let i=0;i<6;i++)if(a.k[i])for(let j=0;j<6;j++)if(i!==j){
 const k=a.k.slice();k[i]--;k[j]++;const b=banks.get(k.join(","));
 const N=a.w.reduce((s,v,i)=>s+abs(v*b.Z-b.w[i]*a.Z),0n),D=2n*a.Z*b.Z;
 // beta=3log(z) <= 3(z-1); TV <= tanh(beta) <= beta.
 check(N*den<=D*3n*(num-den),"one-staple TV");
 if(N*bestD>bestN*D){bestN=N;bestD=D;}pairs++;
}
function gcd(a,b){while(b){const t=a%b;a=b;b=t;}return a;}
const g=gcd(bestN,bestD);bestN/=g;bestD/=g;
console.log({verdict:"PASS",linkChecks,faceChecks,distChecks,S3StapleHistograms:banks.size,exactTVComparisons:pairs,maxTV:Number(bestN.toString().slice(0,14))*10**(bestN.toString().length-Math.min(14,bestN.toString().length))/(Number(bestD.toString().slice(0,14))*10**(bestD.toString().length-Math.min(14,bestD.toString().length))),maxTVFraction:bestN.toString()+"/"+bestD.toString(),rhoUpper:"108054/1000000"});
// Exact cross-ratio screening through a six-step weak noncommutative Wilson slab.
// Spatial periods one in all three spatial axes, S3, same rational z.
// The reference orbit is the triple identity. Boundary half actions and all
// common factors cancel in cross-ratios. Orbit multiplicities cancel as well.
const inv=mul.map(r=>r.indexOf(0)),cj=(h,g)=>mul[mul[h][g]][inv[h]],comm=(g,h)=>mul[mul[mul[g][h]][inv[g]]][inv[h]];
const xs=Array.from({length:216},(_,i)=>[Math.floor(i/36),Math.floor(i/6)%6,i%6]),idx=x=>x[0]*36+x[1]*6+x[2];
const reps=[],orbits=Array(216).fill(-1),sizes=[];
for(let i=0;i<216;i++)if(orbits[i]<0){const ns=[...new Set(perms.map((_,h)=>idx(xs[i].map(g=>cj(h,g)))))];for(const j of ns)orbits[j]=reps.length;reps.push(i);sizes.push(ns.length);}
const n=reps.length;
const s=xs.map(x=>tr[comm(x[0],x[1])]+tr[comm(x[0],x[2])]+tr[comm(x[1],x[2])]);
const m=s.map(k=>1001n**BigInt(k)*1000n**BigInt(9-k));
const smallpow=Array.from({length:10},(_,k)=>num**BigInt(k)*den**BigInt(9-k));
const A=Array.from({length:n},()=>Array(n).fill(0n));
for(let i=0;i<n;i++){const a=reps[i],x=xs[a];for(let b=0;b<216;b++){
  const y=xs[b];let v=0n;for(let h=0;h<6;h++){const k=x.reduce((sum,g,e)=>sum+tr[mul[g][inv[cj(h,y[e])]]],0);v+=smallpow[k];}
  A[i][orbits[b]]+=m[a]*m[b]*v;
}}
const mm=(a,b)=>a.map((r,i)=>b[0].map((_,j)=>r.reduce((v,u,k)=>v+u*b[k][j],0n)));
const A2=mm(A,A), A4=mm(A2,A2), A6=mm(A4,A2);
let crossChecks=0,bestCrossN=0n,bestCrossD=1n;
const rhoN=108054n,rhoD=1000000n,epsN=432n*rhoN**4n,epsD=rhoD**4n; // eps <=144 E rho^(ell-2)
check(2n*epsN<epsD,"epsilon < 1/2");
for(let i=0;i<n;i++)for(let j=0;j<n;j++){
 const x=A6[i][j]*A6[0][0],y=A6[i][0]*A6[0][j],hi=x>y?x:y,lo=x>y?y:x;
 check(hi*epsD<=lo*(epsD+2n*epsN),"weak slab cross-ratio");
 if((hi-lo)*bestCrossD>bestCrossN*lo){bestCrossN=hi-lo;bestCrossD=lo;}crossChecks++;
}
console.log({slabVerdict:"PASS",gaugeOrbits:n,crossRatioChecks:crossChecks,epsilonBound:Number(epsN)/Number(epsD),maxRatioExcessOrder:bestCrossN===0n?"zero":bestCrossN.toString().length-bestCrossD.toString().length});
