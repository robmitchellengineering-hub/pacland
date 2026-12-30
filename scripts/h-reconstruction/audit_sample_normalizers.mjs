// Exact binary normalizer audit, 30 Dec. Run from repo root: node scripts/h-reconstruction/audit_sample_normalizers.mjs
// Baseline 43246dd43ba2150ecee829acd988d07d3ccced15. No external dependencies.
// The 113-dimensional intertwiner samples are NOT normalizers; this does not exclude other candidates.
import fs from 'node:fs';
import assert from 'node:assert/strict';
const read = name => JSON.parse(fs.readFileSync('docs/research/'+name,'utf8'));
const d=read('H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json');
const e=read('H-NILPOTENT-ENVELOPE-INTERTWINER-DEC30.json');
const deck=read('H-INFINITY-DECK-INTEGRAL-ACTIONS.json');
const n=35, mask=(1n<<35n)-1n;
const pack=a=>a.reduce((s,b,i)=>s|((BigInt(b)&1n)<<BigInt(i)),0n);
const split=a=>Array.from({length:n},(_,i)=>(a>>BigInt(i*n))&mask);
const flat=a=>a.reduce((s,b,i)=>s|(b<<BigInt(i*n)),0n);
const mul=(a,b)=>a.map(row=>{let z=0n;for(let j=0;j<n;j++)if((row>>BigInt(j))&1n)z^=b[j];return z});
const inv=a=>{let r=a.map((v,i)=>v|(1n<<BigInt(n+i)));for(let i=0;i<n;i++){let j=r.findIndex((x,j)=>j>=i&&((x>>BigInt(i))&1n));assert(j>=0,'singular matrix');[r[i],r[j]]=[r[j],r[i]];for(j=0;j<n;j++)if(j!==i&&((r[j]>>BigInt(i))&1n))r[j]^=r[i]}return r.map(x=>x>>BigInt(n))};
const B=d.basis.map(pack), A=deck.actions.map(a=>a.map(pack)), eq=(a,b)=>a.every((x,i)=>x===b[i]);
assert.equal(B.length,210);
assert(d.basis.every((b,i)=>d.free.every((f,j)=>b[f]===Number(i===j))));
function reduce(x){for(let j=0;j<B.length;j++)if((x>>BigInt(d.free[j]))&1n)x^=B[j];return x}
function audit(P){const I=inv(P);const res=B.map(b=>reduce(flat(mul(mul(P,split(b)),I))));
const piv=new Map();for(let x of res){while(x){let k=x.toString(2).length-1;if(piv.has(k))x^=piv.get(k);else{piv.set(k,x);break}}}
const first=res.findIndex(x=>x!==0n);
return {fail:res.filter(x=>x!==0n).length,residualRank:piv.size,intersectionDim:210-piv.size,firstBasisIndex:first,firstResidualHex:first<0?null:res[first].toString(16)}}
const control=A.map(a=>audit(a)); assert.equal(control.length,16);assert(control.every(x=>x.fail===0&&x.intersectionDim===210));
const results=e.ambientIntertwiner.map(item=>{
const P=item.example.map(BigInt);let good=0;for(let h=0;h<16;h++){let k=0;item.perm.forEach((v,j)=>{if(h&(1<<j))k|=1<<v});if(eq(mul(P,A[h]),mul(A[k],P)))good++}
assert.equal(good,16);
return {perm:item.perm,deckLaws:good,...audit(P)}
});
assert.deepEqual(results.map(x=>x.fail),[207,207,207]);
assert.deepEqual(results.map(x=>x.residualRank),[102,96,89]);
assert.deepEqual(results.map(x=>x.intersectionDim),[108,114,121]);
console.log(JSON.stringify({baseline:'43246dd43ba2150ecee829acd988d07d3ccced15',deckControls:control.length,results,scope:'Three archived witnesses excluded; full 113-dimensional spaces unresolved.'},null,2));
// Next: use residual equations with independent unknown conjugation action or characteristic flags;
// neither the sample failures nor the quotient-level section prove global nonexistence.
