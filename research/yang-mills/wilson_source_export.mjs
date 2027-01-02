// Calibrated SectionData -> finite pairWord tensor networks. Exact rational snapshots.
// Input polynomials already contain a^-d * SectionData.evalC(scaled terminal^-1 label).
// No continuum coefficient choice or Haar expectation is synthesized here.
const gcd=(a,b)=>{a=a<0n?-a:a;b=b<0n?-b:b;while(b){[a,b]=[b,a%b]}return a}
const R=(n,d=1n)=>{if(!d)throw Error('zero denominator');if(d<0n){n=-n;d=-d}let g=gcd(n,d);return [n/g,d/g]}
const rat=x=>{if(typeof x==='number'&&!Number.isSafeInteger(x))throw Error('exact rational required');if(typeof x!=='number'&&typeof x!=='string'&&typeof x!=='bigint')throw Error('rational scalar required');let a=String(x).split('/');if(a.length>2)throw Error('bad fraction');return R(BigInt(a[0]),a.length===2?BigInt(a[1]):1n)}
const add=(a,b)=>R(a[0]*b[1]+a[1]*b[0],a[1]*b[1]),neg=a=>[-a[0],a[1]],mul=(a,b)=>R(a[0]*b[0],a[1]*b[1]),abs=a=>a[0]<0n?neg(a):a;
const z=R(0n),one=R(1n);
const pow=(a,k)=>{let b=one;for(let i=0;i<k;i++)b=mul(b,a);return b}
const txt=a=>a[1]===1n?String(a[0]):String(a[0])+'/'+String(a[1]);
const cx=x=>Array.isArray(x)?(x.length===2?[rat(x[0]),rat(x[1])]: (()=>{throw Error('complex pair')})()):[rat(x),z];
const ca=(a,b)=>[add(a[0],b[0]),add(a[1],b[1])],cc=a=>[a[0],neg(a[1])],cm=(a,b)=>[add(mul(a[0],b[0]),neg(mul(a[1],b[1]))),add(mul(a[0],b[1]),mul(a[1],b[0]))];
const cn=a=>add(abs(a[0]),abs(a[1])),ct=a=>a[1][0]===0n?txt(a[0]):[txt(a[0]),txt(a[1])];
const invword=w=>w.slice().reverse().map(e=>-e);
const mod=(x,L)=>((x%L)+L)%L;
const point=x=>{if(!Array.isArray(x)||x.length!==4||!x.every(Number.isSafeInteger))throw Error('four integer coordinates required');return x};
const plus=(a,b)=>a.map((v,i)=>v+b[i]);const step=(i,n=1)=>[0,1,2,3].map(j=>j===i?n:0);
const pk=x=>x.join(',');
function geometry(L,D,axis=3){
 if(!Number.isSafeInteger(L)||L<3||!Number.isSafeInteger(D)||D<=0||L%D!==0||!Number.isSafeInteger(4*L**4)||!Number.isInteger(axis)||axis<0||axis>3)throw Error('invalid lattice');
 const wrap=x=>point(x).map(v=>mod(v,L));
 const edge=(x,i)=>{if(!Number.isInteger(i)||i<0||i>3)throw Error('invalid axis');return 1+i+4*wrap(x).reduce((a,b)=>a*L+b,0)};
 const mapEdge=(x,i,reflect,shift)=>{x=point(x).slice();if(reflect){x[axis]=-x[axis];if(i===axis){x[axis]--;return -edge(x,i)}}else{x[axis]+=shift*D}return edge(x,i)};
 return {L,D,axis,wrap,edge,mapEdge};
}
const unit=()=>({c:[one,z],words:[],boundary:[]});
function prod(a,b){let off=a.words.length;return {c:cm(a.c,b.c),words:a.words.concat(b.words),boundary:a.boundary.concat(b.boundary.map(v=>({...v,word:v.word+off})))}}
function scale(t,c){return {...t,c:cm(c,t.c)}}
function canonical(terms){
 // All emitted words are fully boundary-fixed. Sorting independent factors merges identical monomials.
 let out=new Map;
 for(const t of terms){let fs=t.words.map((w,i)=>[w.edges,...t.boundary.filter(b=>b.word===i).sort((a,b)=>a.corner-b.corner).map(b=>b.value)]);
 fs.sort((a,b)=>JSON.stringify(a).localeCompare(JSON.stringify(b)));let k=JSON.stringify(fs),old=out.get(k);out.set(k,{fs,c:old?ca(old.c,t.c):t.c})}
 return [...out.values()].filter(t=>cn(t.c)[0]!==0n).map(t=>({c:t.c,words:t.fs.map(f=>({edges:f[0],closed:false})),boundary:t.fs.flatMap((f,i)=>[{word:i,corner:0,value:f[1]},{word:i,corner:f[0].length,value:f[2]}])}));
}
function forest(stencil){
 // Tree paths on the COVER, before wrapping. Each token has its own gauge chart.
 const sites=new Map(stencil.map(x=>[pk(point(x)),x]));if(sites.size!==stencil.length)throw Error('duplicate stencil points');
 let adj=new Map([...sites.keys()].map(k=>[k,[]])),used=new Set;
 for(const [k,x] of sites)for(let i=0;i<4;i++){let y=plus(x,step(i)),l=pk(y);if(sites.has(l)){let e={x,i,sgn:1};used.add(k+':'+i);adj.get(k).push([l,e]);adj.get(l).push([k,{x,i,sgn:-1}])}}
 let paths=new Map;
 for(let root of [...sites.keys()].sort()){if(paths.has(root))continue;paths.set(root,[]);let q=[root];for(let j=0;j<q.length;j++)for(let [next,e] of adj.get(q[j]))if(!paths.has(next)){paths.set(next,paths.get(q[j]).concat([e]));q.push(next)}}
 return {used,paths};
}
function simplify(w){let s=[];for(let e of w){if(s.length&&s[s.length-1]===-e)s.pop();else s.push(e)}return s}
function lowerToken(token,site,geo,n,reflect=false,shift=0,treeGauge=false){
 if(!Number.isSafeInteger(n)||n<1)throw Error('representation dimension');point(site);
 if(!Array.isArray(token.stencil)||!Array.isArray(token.terms))throw Error('stencil and terms required');
 if(treeGauge&&token.gaugeInvariant!==true)throw Error('tree gauge requires certified actual source invariance');
 let {used,paths}=forest(token.stencil),err=rat(token.error??0);if(err[0]<0n)throw Error('negative source error');
 if(treeGauge&&new Set(token.stencil.map(x=>pk(geo.wrap(plus(site,x))))).size!==token.stencil.length)throw Error('wrapped stencil aliases; cannot tree-gauge');
 let B=z,ts=[];
 const pe=e=>e.sgn*geo.mapEdge(plus(site,e.x),e.i,reflect,shift);
 for(let mon of token.terms){
   let c=cx(mon.coefficient);if(reflect)c=cc(c);B=add(B,cn(c));let t={c,words:[],boundary:[]},zero=false;
   for(let v of mon.variables){
     let x=point(v.origin),i=v.axis,a=v.row,b=v.col;
     if(!used.has(pk(x)+':'+i)||![a,b].every(j=>Number.isInteger(j)&&j>=0&&j<n)||typeof v.conjugate!=='boolean')throw Error('invalid UsedEdges/index');
     let w=treeGauge?simplify(paths.get(pk(x)).map(pe).concat([pe({x,i,sgn:1})],invword(paths.get(pk(plus(x,step(i)))).map(pe)))):[pe({x,i,sgn:1})];
     // Reflection pulls back the link(s); complex conjugation acts on the resulting matrix entry.
     if(v.conjugate!==reflect){w=invword(w);[a,b]=[b,a]}
     if(!w.length){if(a!==b)zero=true;continue}
     let j=t.words.length;t.words.push({edges:w,closed:false});t.boundary.push({word:j,corner:0,value:a},{word:j,corner:w.length,value:b})
   }
   if(!zero)ts.push(t);
 }
 return {terms:canonical(ts),bound:B,error:err};
}
function times(A,B){
 let bound=mul(A.bound,B.bound);
 // ||a b - ahat bhat|| <= ea||bhat|| + eb||ahat|| + ea eb.
 let error=add(add(mul(A.error,B.bound),mul(B.error,A.bound)),mul(A.error,B.error));
 return {terms:canonical(A.terms.flatMap(a=>B.terms.map(b=>prod(a,b)))),bound,error};
}
function lowerWord(word,tokens,geo,n,reflect=false,shift=0,treeGauge=false){
 let terms=[],bound=z,error=z;
 for(let row of word.placements){
   let A={terms:[unit()],bound:one,error:z};
   for(let {token,site} of row.factors){if(!Object.hasOwn(tokens,token))throw Error('unknown token');A=times(A,lowerToken(tokens[token],site,geo,n,reflect,shift,treeGauge))}
   let w=cx(row.weight);if(reflect)w=cc(w);
   let esc=rat(row.weightError??0);if(esc[0]<0n)throw Error('negative weight error');
   let mesh=pow(R(1n,BigInt(geo.D)),4*row.factors.length);
   w=cm(w,[mesh,z]);esc=mul(esc,mesh);
   let wbound=cn(w);
   terms.push(...A.terms.map(t=>scale(t,w)));
   bound=add(bound,mul(wbound,A.bound));
   error=add(error,add(add(mul(wbound,A.error),mul(esc,A.bound)),mul(esc,A.error)));
 }
 return {terms:canonical(terms),bound,error};
}
function lowerPairs({L,D,axis=3,n,tokens,words,requests,step=1,treeGauge=false}){
 let geo=geometry(L,D,axis),ps=[],real=[],imag=[],errors=[];
 if(!Number.isSafeInteger(step)||step<1)throw Error('positive integer step required');
 for(let r of requests){
   if(!Number.isSafeInteger(r.lag)||r.lag<0||!Number.isSafeInteger(step*r.lag*D)||!Object.hasOwn(words,r.left)||!Object.hasOwn(words,r.right))throw Error('invalid pair request');
   let A=lowerWord(words[r.left],tokens,geo,n,true,0,treeGauge),B=lowerWord(words[r.right],tokens,geo,n,false,step*r.lag,treeGauge),P=times(A,B);
   let pack=(mode)=>{let ts=P.terms.map(t=>({coefficient:mode===0?txt(t.c[0]):mode===1?txt(t.c[1]):ct(t.c),words:t.words,boundary:t.boundary})).filter(t=>t.coefficient!=='0');return {...r,terms:ts.length?ts:[{coefficient:'0',words:[],boundary:[]}]}};
   ps.push(pack(-1));real.push(pack(0));imag.push(pack(1));errors.push({...r,error:txt(P.error),coefficientSup:txt(P.bound)});
 }
 return {pairs:ps,realPairs:real,imagPairs:imag,errors,scope:'complex pairs for general unitary representation; real/imag coefficient split only for real-moment backend (defining SU(n)); exact supplied coefficient snapshots, no expectation computed'};
}
function wilsonFaces(geo,beta,cutoff){
 // Full periodic Wilson face bank, no deleted faces or replacement denominator.
 let out=[],L=geo.L;for(let k=0;k<L**4;k++){let q=k,x=Array(4);for(let i=3;i>=0;i--){x[i]=q%L;q=Math.floor(q/L)}
 for(let i=0;i<4;i++)for(let j=i+1;j<4;j++)out.push({id:pk(x)+':'+i+','+j,edges:[geo.edge(x,i),geo.edge(plus(x,step(i)),j),-geo.edge(plus(x,step(j)),i),-geo.edge(x,j)],beta,cutoff})}return out;
}
export {geometry,lowerToken,lowerWord,lowerPairs,wilsonFaces,rat,txt,cx,ct,ca,cc,cm,cn,add,mul,neg,abs,R,z,one};
