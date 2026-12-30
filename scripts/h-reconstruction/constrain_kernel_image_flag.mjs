// Run from PACLAND root.  Exact GF(2) linear constraints, no npm dependencies.
// P normalizing S and inducing an invertible map on Q preserves K=ker Q.
// Consequently P preserves K(U) for every characteristic U, and S^{-1}(U).
import fs from 'node:fs';
import assert from 'node:assert/strict';
const read=n=>JSON.parse(fs.readFileSync('docs/research/'+n,'utf8'));
const d=read('H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json');
const deck=read('H-INFINITY-DECK-INTEGRAL-ACTIONS.json');
const e=read('H-NILPOTENT-ENVELOPE-INTERTWINER-DEC30.json');
const f=read('H-RESTRICTED-SQUARE-AMBIENT-FILTRATION-DEC30.json');
const n=35, mask=(1n<<35n)-1n;
const pack=a=>a.reduce((s,b,i)=>s|((BigInt(b)&1n)<<BigInt(i)),0n);
const split=a=>Array.from({length:n},(_,i)=>(a>>BigInt(i*n))&mask);
const parity=x=>{let p=0n;while(x){p^=1n;x&=x-1n}return p};
const mv=(a,v)=>a.reduce((s,r,i)=>s|(parity(r&v)<<BigInt(i)),0n);
const tr=a=>Array.from({length:n},(_,j)=>a.reduce((s,r,i)=>s|(((r>>BigInt(j))&1n)<<BigInt(i)),0n));
function ins(M,x){while(x){let k=x.toString(2).length-1;if(M.has(k))x^=M.get(k);else{M.set(k,x);return true}}return false}
function nullRows(M,n){let out=[];for(let i=0;i<n;i++)if(!M.has(i)){let x=1n<<BigInt(i);for(let k=0;k<n;k++)if(M.has(k)&&parity(M.get(k)&x))x^=1n<<BigInt(k);out.push(x)}return out}
function orth(rows){let M=new Map();for(let x of rows)ins(M,x);return nullRows(M,n)}
function relations(a){let M=new Map(),out=[];for(let i=0;i<a.length;i++){let x=a[i],c=1n<<BigInt(i);while(x){let k=x.toString(2).length-1;if(M.has(k)){let [b,t]=M.get(k);x^=b;c^=t}else{M.set(k,[x,c]);break}}if(!x)out.push(c)}return out}
function combine(a,c){let z=0n;for(let i=0;i<a.length;i++)if((c>>BigInt(i))&1n)z^=a[i];return z}
function image(rows,space){let M=new Map();outer:for(let a of rows)for(let v of space){ins(M,mv(a,v));if(M.size===35)break outer}return [...M.values()]}
function canonical(rows){let M=new Map();for(let x of rows)ins(M,x);for(let i=0;i<n;i++)if(M.has(i))for(let j=i+1;j<n;j++)if(M.has(j)&&((M.get(j)>>BigInt(i))&1n))M.set(j,M.get(j)^M.get(i));return [...M.entries()].sort((a,b)=>a[0]-b[0]).map(x=>x[1])}
const B=d.basis.map(pack), K=relations(B.map((_,i)=>pack(d.Q.map(r=>r[i])))).map(c=>combine(B,c));
assert.equal(K.length,198);
const U=f.ambientSpaces.find(x=>x.name==='R-image-2').v.map(BigInt);
assert.equal(canonical(U).length,18);
const W=canonical(image(K.map(split),U));
const T=canonical(orth(image(B.map(split).map(tr),orth(U))));
assert.equal(W.length,17);assert.equal(T.length,20);
const A=deck.actions.map(a=>a.map(pack));
const outer=(u,v)=>{let x=0n;for(let r=0;r<n;r++)if((u>>BigInt(r))&1n)x|=v<<BigInt(r*n);return x};
let seed=20261230;function random(){seed^=seed<<13;seed^=seed>>>17;seed^=seed<<5;return seed>>>0}
let reports=[];
for(const item of e.ambientIntertwiner){
 const p=item.perm,pm=h=>p.reduce((s,k,j)=>s|(((h>>j)&1)<<k),0);
 let M=new Map();
 for(let h of [1,2,4,8])for(let r=0;r<n;r++)for(let c=0;c<n;c++){let x=0n;for(let k=0;k<n;k++){if((A[h][k]>>BigInt(c))&1n)x^=1n<<BigInt(r*n+k);if((A[pm(h)][r]>>BigInt(k))&1n)x^=1n<<BigInt(k*n+c)}ins(M,x)}
 const deckDim=1225-M.size;assert.equal(deckDim,152);
 function preserve(V){for(let v of V)for(let u of orth(V))ins(M,outer(u,v))}
 for(let o of [...f.ambientSpaces,...e.envelope.flags].filter(o=>o.v.length>0&&o.v.length<35))preserve(o.v.map(BigInt));
 const baseline=1225-M.size;assert.equal(baseline,113);preserve(T);assert.equal(1225-M.size,113);preserve(W);assert.equal(1225-M.size,112);
 const basis=nullRows(M,1225);let histogram={},example=null;
 for(let t=0;t<128;t++){let x=basis.reduce((s,b)=>s^((random()&1)?b:0n),0n),v=split(x),R=new Map();for(let y of v)ins(R,y);
 let r=R.size;histogram[r]=(histogram[r]??0)+1;if(r===35&&!example){assert([...M.values()].every(y=>parity(y&x)===0n));example=v.map(String)}}
 assert(example,'no invertible sample');reports.push({p,deckDim,baseline,newDim:112,histogram,example});
}
console.log(JSON.stringify({Udim:18,T:T.map(String),W:W.map(String),reports,scope:'necessary linear flags only; no normalizer or quotient lift claimed'},null,2));
