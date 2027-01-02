import {geometry,lowerToken,lowerWord,lowerPairs,wilsonFaces,cx,ct,ca,cc,cm,cn,rat,txt,add,mul,neg,R,z,one} from './wilson_source_export.mjs';
const check=(b,m)=>{if(!b)throw Error(m)},eq=(a,b)=>JSON.stringify(ct(a))===JSON.stringify(ct(b));
const I=cx([0,1]),O=cx(0),U=cx(1),N=cx(-1),id=[[U,O],[O,U]];
const adj=M=>M[0].map((_,i)=>M.map(row=>cc(row[i]))),mm=(a,b)=>a.map(row=>b[0].map((_,i)=>row.reduce((s,x,j)=>ca(s,cm(x,b[j][i])),O)));
const q8=[id,[[N,O],[O,N]],[[I,O],[O,cc(I)]],[[cc(I),O],[O,I]],[[O,U],[N,O]],[[O,N],[U,O]],[[O,I],[I,O]],[[O,cc(I)],[cc(I),O]]];
const geo=geometry(8,2,3),s=[[0,0,0,0],[1,0,0,0],[0,0,0,1],[1,0,0,1]];
const v=(x,i,a,b,c=false)=>({origin:x,axis:i,row:a,col:b,conjugate:c});
let terms=[];for(let a=0;a<2;a++)for(let b=0;b<2;b++)for(let c=0;c<2;c++)for(let d=0;d<2;d++)terms.push({coefficient:['2/3','1/7'],variables:[v(s[0],0,a,b),v(s[1],3,b,c),v(s[2],0,d,c,true),v(s[0],3,a,d,true)]});
terms.push({coefficient:['-1/3','2/5'],variables:[]});
const tok={stencil:s,terms,gaugeInvariant:true,error:'1/100'};
let tokens={A:tok,B:{...tok,terms:[{coefficient:1,variables:[]}]}};
let words={a:{placements:[{weight:['1/3','2/7'],factors:[{token:'A',site:[7,0,0,1]}]},{weight:2,factors:[]}]},b:{placements:[{weight:'3/5',weightError:'1/200',factors:[{token:'A',site:[0,2,0,1]},{token:'B',site:[0,2,0,2]}]}]}};
let requests=[{left:'a',right:'b',lag:0},{left:'b',right:'a',lag:1},{left:'a',right:'a',lag:2}];
let data={L:8,D:2,n:2,tokens,words,requests},a=lowerPairs(data),b=lowerPairs({...data,treeGauge:true});
let seed=173;const rnd=()=>{seed=(1664525*seed+1013904223)>>>0;return seed>>>16};
function evalNet(p,F,cache){let sum=O;for(let t of p.terms){let c=cx(t.coefficient);for(let j=0;j<t.words.length;j++){let w=t.words[j],k=w.edges.join(','),m=cache.get(k);if(!m){m=id;for(let e of w.edges)m=mm(m,e>0?F(e):adj(F(-e)));cache.set(k,m)}let l=t.boundary.find(x=>x.word===j&&x.corner===0),r=t.boundary.find(x=>x.word===j&&x.corner===w.edges.length);c=cm(c,m[l.value][r.value]);if(cn(c)[0]===0n)break}sum=ca(sum,c)}return sum}
function directToken(token,site,F,reflect,lag){let tot=O;for(let t of token.terms){let c=cx(t.coefficient);for(let v of t.variables){let x=site.map((a,i)=>a+v.origin[i]);if(reflect)x[3]=-x[3];else x[3]+=2*lag;
 let m;if(reflect&&v.axis===3){x[3]--;m=adj(F(geo.edge(x,v.axis)))}else m=F(geo.edge(x,v.axis));let y=m[v.row][v.col];c=cm(c,v.conjugate?cc(y):y)}tot=ca(tot,c)}return reflect?cc(tot):tot}
function directWord(w,F,reflect,lag){let s=O;for(let t of w.placements){let c=cx(t.weight);if(reflect)c=cc(c);c=cm(c,cx('1/'+(2n**BigInt(4*t.factors.length))));for(let v of t.factors)c=cm(c,directToken(tokens[v.token],v.site,F,reflect,lag));s=ca(s,c)}return s}
let pairs=0;for(let j=0;j<12;j++){let map=new Map,cache=new Map;const F=e=>{if(!map.has(e))map.set(e,q8[rnd()%8]);return map.get(e)};
 for(let i=0;i<requests.length;i++){let r=requests[i],expect=cm(directWord(words[r.left],F,true,0),directWord(words[r.right],F,false,r.lag));
 check(eq(evalNet(a.pairs[i],F,cache),expect),'raw pair');check(eq(evalNet(b.pairs[i],F,cache),expect),'tree pair');check(eq(ca(evalNet(a.realPairs[i],F,cache),cm(I,evalNet(a.imagPairs[i],F,cache))),expect),'split coefficients');pairs++}}
check(wilsonFaces(geometry(3,1),1,2).length===486,'full faces');
let reject=false;try{lowerToken({...tok,gaugeInvariant:false},[0,0,0,0],geo,2,false,0,true)}catch{reject=true}check(reject,'tree invariance gate');
// Exact cube with detached square; source F is not a central face function.
const es=new Map;const eid=(x,i)=>{let k=x.join(',')+':'+i;if(!es.has(k))es.set(k,es.size);return es.get(k)};
const sq=(x,i,j)=>{let y=x.slice(),z=x.slice();y[i]++;z[j]++;return [eid(x,i),eid(y,j),eid(z,i),eid(x,j)]};
let fs=[sq([0,0,0],0,1),sq([0,0,1],0,1),sq([0,0,0],0,2),sq([0,1,0],0,2),sq([0,0,0],1,2),sq([1,0,0],1,2),sq([4,4,4],0,1)];
let mask=fs.map(f=>f.reduce((s,e)=>s|(1<<e),0)),E=es.size,M=1<<fs.length;
const pop=v=>{let n=0;while(v){v&=v-1;n++}return n};
let pops=Array.from({length:M},(_,i)=>pop(i)),bank=Array.from({length:M},()=>[0n,0n,0n,0n]),wt=Array.from({length:M},(_,i)=>1n<<BigInt(pops[i]));
// Group exact configurations by plaquette signs and the extra source link sign before summing.
let hist=new Map;for(let u=0;u<1<<E;u++){let w=0;mask.forEach((m,i)=>{if(!(pop(u&m)%2))w|=1<<i});let sg=(u>>fs[0][0]&1),key=w*2+sg;hist.set(key,(hist.get(key)||0n)+1n)}
for(let [key,mult] of hist){let w=key>>1,F=BigInt(2+(w&1?1:-1)+(key&1?-1:1)),G=BigInt(1-2*(w&2?1:-1));for(let m=0;m<M;m++){let x=mult*wt[m&w],r=bank[m];r[0]+=x;r[1]+=x*F;r[2]+=x*G;r[3]+=x*F*G}}
let J=bank.map(([Z,F,G,FG],m)=>2n*(Z*FG-F*G)*4n**BigInt(pops[m]));
let K=J.map((_,m)=>{let a=0n;for(let n=m;;n=(n-1)&m){let d=pops[m^n];a+=(d%2?-1n:1n)*9n**BigInt(d)*J[n];if(!n)break}return a});
const touch=(l,r)=>l.some(e=>r.includes(e));
function component(m){let frontier=[fs[0]],seen=0,reached=false;for(let j=0;j<frontier.length;j++){if(!reached&&touch(frontier[j],fs[1])){reached=true;frontier.push(fs[1])}for(let f=0;f<fs.length;f++)if((m>>f&1)&&!(seen>>f&1)&&touch(frontier[j],fs[f])){seen|=1<<f;frontier.push(fs[f])}}return {seen,reached,frontier}}
let groups=new Map,zeros=0;for(let m=0;m<M;m++){let {seen,reached}=component(m);if(!reached){check(K[m]===0n,'odd cancellation');zeros++}else groups.set(seen,(groups.get(seen)||0n)+K[m]*9n**BigInt(fs.length-pops[m]))}
let sum=0n;for(let [g,val] of groups){let {frontier}=component(g),shell=0;for(let f=0;f<fs.length;f++)if(!(g>>f&1)&&frontier.some(x=>touch(x,fs[f])))shell|=1<<f;
 let exterior=(M-1)^(g|shell);check(val*2n**BigInt(2*E)===K[g]*9n**BigInt(pops[shell])*4n**BigInt(pops[exterior])*bank[exterior][0]**2n,'exterior identity');sum+=val}
check(sum===J[M-1]&&sum!==0n,'full connected covariance');
console.log(JSON.stringify({rawPairs:pairs,treePairs:pairs,coefficientSplits:pairs,fullFaces:486,cubeConfigurations:1<<E,subsetBanks:M,disconnectedZeros:zeros,connectedGroups:groups.size,verdict:'PASS'}));
