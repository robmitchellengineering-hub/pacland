// Exact finite cochain / localized repair checks. No numerical eigensolver.
const assert=(b,m)=>{if(!b)throw Error(m)}
const xor=(s,k)=>s.has(k)?s.delete(k):s.add(k)
const key=(x,m)=>x.join(',')+':'+m
const get=k=>{const [x,m]=k.split(':');return [x.split(',').map(Number),+m]}
const add=(x,i,a,L)=>x.map((v,j)=>j===i?(v+a+L[i])%L[i]:v)
const bits=(m,d)=>Array.from({length:d},(_,i)=>i).filter(i=>m>>i&1)
const boundary=(s,L)=>{let out=new Set;for(let k of s){let[x,m]=get(k);for(let i of bits(m,L.length)){xor(out,key(x,m^(1<<i)));xor(out,key(add(x,i,1,L),m^(1<<i)))}}return out}
const cob=(s,L)=>{let out=new Set;for(let k of s){let[x,m]=get(k);for(let i of bits(((1<<L.length)-1)^m,L.length)){xor(out,key(x,m|1<<i));xor(out,key(add(x,i,-1,L),m|1<<i))}}return out}
const dual=(s,L,inv=false)=>{let out=new Set;for(let k of s){let[x,m]=get(k),n=((1<<L.length)-1)^m;
 // primal to dual shifts complementary axes -1; inverse shifts dual axes +1.
 for(let i of bits(inv?m:n,L.length))x=add(x,i,inv?1:-1,L);
 xor(out,key(x,n))}return out}
const equal=(a,b)=>a.size===b.size&&[...a].every(k=>b.has(k))
const comps=(s,L)=>{let idx=new Map;for(let k of s){for(let f of boundary(new Set([k]),L)){if(!idx.has(f))idx.set(f,[]);idx.get(f).push(k)}}
 let todo=new Set(s),out=[];while(todo.size){let k=todo.values().next().value,cc=new Set([k]),q=[k];todo.delete(k);for(let i=0;i<q.length;i++){for(let f of boundary(new Set([q[i]]),L)){for(let n of idx.get(f)||[])if(todo.delete(n)){cc.add(n);q.push(n)}}}out.push(cc)}return out}
function box(s,L){return L.map((n,i)=>{let a=new Set;for(let k of s){let[x,m]=get(k);a.add(x[i]);if(m>>i&1)a.add((x[i]+1)%n)}let v=[...a].sort((a,b)=>a-b),best=-1,root=0;for(let j=0;j<v.length;j++){let gap=(v[(j+1)%v.length]-v[j]+n)%n;if(v.length===1)gap=n;if(gap>best){best=gap;root=v[(j+1)%v.length]}}return [root,n-best]})}
function fill(s,L){assert(boundary(s,L).size===0,'not a cycle');let b=box(s,L);assert(b.every(([r,w],i)=>2*w<L[i]),'not short');let cur=new Set(s),out=new Set;
 for(let i=0;i<L.length;i++){let proj=new Set;for(let k of cur){let[x,m]=get(k);if(m>>i&1)continue;let [r,w]=b[i],h=(x[i]-r+L[i])%L[i];assert(h<=w,'box');let y=x.slice();y[i]=r;xor(proj,key(y,m));for(let j=0;j<h;j++){y[i]=(r+j)%L[i];xor(out,key(y,m|1<<i))}}cur=proj}
 assert(cur.size===0,'positive-degree projection');assert(equal(boundary(out,L),s),'chain homotopy');return out}
function repair(D,L){let out=new Set;for(let s of comps(dual(D,L),L)){for(let k of dual(fill(s,L),L,true))xor(out,k)}assert(equal(cob(out,L),D),'cochain repair');return out}
const slice=(s,t)=>{let out=new Set;for(let k of s){let[x,m]=get(k);if(x[3]===t&&!(m&8))out.add(key(x.slice(0,3),m))}return out}
const plus=(a,b)=>{let s=new Set(a);for(let k of b)xor(s,k);return s}
function winding(s,L,d){let x=Array(L.length).fill(0),b=0;for(let i=0;i<L[d];i++){x[d]=i;b^=+s.has(key(x,1<<d))}return b}
let seed=37;const rnd=n=>{seed=(1664525*seed+1013904223)>>>0;return seed%n}
let nRepair=0,nSlice=0,nComponents=0,nWinding=0,nGeometry=0;
const L=[17,19,21,23], ls=L.slice(0,3);
for(let z=0;z<160;z++){
 let u=new Set;let systems=2+rnd(4);
 for(let j=0;j<systems;j++){let x=L.map(n=>rnd(n));for(let i=0;i<1+rnd(4);i++){let y=x.map((a,k)=>(a+rnd(3)-1+L[k])%L[k]);xor(u,key(y,1<<rnd(4)))}}
 let D=cob(u,L),dd=dual(D,L);assert(boundary(dd,L).size===0,'Bianchi');assert(equal(dual(dd,L,true),D),'dual inverse');for(let k of u){let s=new Set([k]);assert(equal(dual(cob(s,L),L),boundary(dual(s,L),L)),'dual coboundary');nGeometry++}
 let cc=comps(dd,L);nComponents+=cc.length;
 if(cc.some(s=>box(s,L).some(([r,w],i)=>2*(w+2)>=L[i])))continue;
 let c=repair(D,L),flat=plus(u,c);assert(cob(flat,L).size===0,'flat');nRepair++;
 for(let t=0;t<L[3];t++){let ut=slice(u,t),Dt=slice(D,t),ct=repair(Dt,ls),global=slice(c,t);assert(equal(cob(ut,ls),Dt),'restriction');let diff=plus(ct,global);assert(cob(diff,ls).size===0,'closed difference');nSlice++;for(let d=0;d<3;d++){assert(winding(diff,ls,d)===0,'same repaired holonomy');assert(winding(plus(ut,ct),ls,d)===winding(slice(flat,0),ls,d),'time-independent winding');nWinding++}}
}
// Exact polymer gas on a finite bank of distinct elementary star surfaces.
// This is a restricted polymer bank, not a full Wilson expectation.
const small=[7,7,7,7];let bank=[];
for(let j=0;j<12;j++){let u=new Set([key([j%3,Math.floor(j/3)%2,0,0],1<<((j+Math.floor(j/3))%4))]);let d=dual(cob(u,small),small);let k=[...d].sort().join(';');if(!bank.some(b=>b.k===k))bank.push({k,d})}
let forbidden=bank.map(a=>bank.map(b=>{if([...a.d].some(k=>b.d.has(k)))return true;let face=new Set([...a.d].flatMap(k=>[...boundary(new Set([k]),small)]));return [...b.d].some(k=>[...boundary(new Set([k]),small)].some(f=>face.has(f)))}));
let valid=0, removal=0, Z=0n, numer=Array(bank.length).fill(0n),joint=bank.map(()=>bank.map(()=>0n)),M=6*bank.length;
for(let m=0;m<1<<bank.length;m++){let ids=bank.map((_,i)=>i).filter(i=>m>>i&1);if(ids.some((i,j)=>ids.slice(j+1).some(k=>forbidden[i][k])))continue;
 let d=new Set,sz=0;for(let i of ids){for(let k of bank[i].d)xor(d,k);sz+=bank[i].d.size}assert(d.size===sz,'disjoint');assert(comps(d,small).length===ids.length,'component factorization');let w=3n**BigInt(M-sz);Z+=w;valid++;
 for(let i of ids){numer[i]+=w;for(let j of ids)joint[i][j]+=w;let rem=new Set(d);for(let k of bank[i].d)xor(rem,k);assert(rem.size===sz-bank[i].d.size,'exact removal');assert(boundary(rem,small).size===0,'closed remainder');removal++}}
for(let i=0;i<bank.length;i++)assert(numer[i]*(3n**BigInt(bank[i].d.size))<=Z,'occupation <= activity');
let nCov=0;for(let i=0;i<bank.length;i++)for(let j=0;j<bank.length;j++){let c=joint[i][j]*Z-numer[i]*numer[j];if(c<0n)c=-c;assert(c<=2n*numer[i]*Z&&c<=2n*numer[j]*Z,'exact marginal covariance');if(i!==j&&forbidden[i][j])assert(joint[i][j]===0n,'incompatible occupancy');nCov++;}
console.log(JSON.stringify({nCov,nGeometry,nRepair,nComponents,nSlice,nWinding,polymerBank:bank.length,valid,removal,verdict:'PASS'}));
