// Exact finite geometry, colored shell code and signed independent-hole polynomial.
const ck=(b,m)=>{if(!b)throw Error(m)},L=4,V=L**4,mod=x=>(x+L)%L,vec=(i,k=1)=>[0,1,2,3].map(j=>i===j?k:0),plus=(a,b)=>a.map((x,j)=>mod(x+b[j]));
const sites=Array.from({length:V},(_,p)=>{let x=[];for(let i=0;i<4;i++){x.push(p%L);p=Math.floor(p/L)}return x}),sid=x=>x.reduceRight((a,b)=>a*L+b,0),eid=(x,i)=>4*sid(x)+i;
const axes=[];for(let i=0;i<4;i++)for(let j=i+1;j<4;j++)axes.push([i,j]);
const fid=(x,i,j)=>6*sid(x)+axes.findIndex(([a,b])=>a===Math.min(i,j)&&b===Math.max(i,j));
const faces=sites.flatMap(x=>axes.map(([i,j])=>({x,i,j,edges:[eid(x,i),eid(plus(x,vec(i)),j),eid(plus(x,vec(j)),i),eid(x,j)]}))),F=faces.length,link=Array.from({length:4*V},()=>[]);
faces.forEach((f,k)=>f.edges.forEach(e=>link[e].push(k)));
const sorted=s=>[...s].sort((a,b)=>a-b),adj=faces.map((f,k)=>sorted(new Set(f.edges.flatMap(e=>link[e]).filter(j=>j!==k))));
const cubes=faces.map(({x,i,j})=>{let out=[];for(let k=0;k<4;k++)if(k!==i&&k!==j)for(let sign of [-1,1]){let b=sign===1?x:plus(x,vec(k,-1)),y=plus(b,vec(k));let side=[fid(b,i,k),fid(plus(b,vec(j)),i,k),fid(b,j,k),fid(plus(b,vec(i)),j,k)];out.push({all:[fid(b,i,j),fid(y,i,j),...side],side})}return out});
const star=cubes.map(a=>new Set(a.flatMap(c=>c.all))),H=star.map((s,k)=>sorted(new Set([...s].flatMap(j=>[...star[j]]).filter(j=>j!==k)))),HS=H.map(a=>new Set(a)),AS=adj.map(a=>new Set(a));
let geometry=0,repair=0;
for(let k=0;k<F;k++){ck(star[k].size===21&&H[k].length<=440,'star degree');for(let v of adj[k]){ck(HS[k].has(v),'edge adjacency subset H');geometry++}
 let side=cubes[k][0].side,seen=new Set([side[0]]),q=[side[0]];for(let i=0;i<q.length;i++)for(let j of side)if(!seen.has(j)&&AS[q[i]].has(j)){seen.add(j);q.push(j)}
 ck(seen.size===4&&side.every(j=>AS[k].has(j)),'side ring');for(let a of adj[k]){ck(side.some(j=>a===j||AS[a].has(j)),'attach neighbor');repair++}
 for(let i=0;i<4;i++)for(let j=i+1;j<4;j++)ck(cubes[k][i].all.filter(v=>v!==k).every(v=>!cubes[k][j].all.includes(v)),'disjoint clean cubes')}
const sources=[F,F+1],Slinks=[new Set([eid([0,0,0,0],0),eid([0,1,0,0],1)]),new Set([eid([2,2,2,2],0),eid([2,2,3,2],2)])];
const ext=adj.map((a,k)=>sorted(new Set(a.concat(sources.filter((_,i)=>faces[k].edges.some(e=>Slinks[i].has(e)))))));
ext.push(...Slinks.map(s=>sorted(new Set([...s].flatMap(e=>link[e])))));
function component(block){let seen=new Set([F]),active=new Set([F]),q=[F],shell=new Set;for(let j=0;j<q.length;j++)for(let v of ext[q[j]])if(!seen.has(v)){seen.add(v);if(block.has(v))shell.add(v);else{q.push(v);active.add(v)}}return {active,shell,connected:active.has(F+1)}}
const equal=(a,b)=>a.size===b.size&&[...a].every(x=>b.has(x));
function comps(J){let todo=new Set(J),out=[];while(todo.size){let x=todo.values().next().value,ss=new Set([x]),q=[x];todo.delete(x);for(let i=0;i<q.length;i++)for(let y of H[q[i]])if(todo.delete(y)){ss.add(y);q.push(y)}out.push(ss)}return out}
function shape(root,Q,B){let seen=new Set([root]),walk=[],color=[B.has(root)?1:0];function dfs(x){for(let i=0;i<H[x].length;i++){let y=H[x][i];if(Q.has(y)&&!seen.has(y)){seen.add(y);walk.push(i);color.push(B.has(y)?1:0);dfs(y);walk.push(H[y].indexOf(x))}}}dfs(root);ck(seen.size===Q.size,'shape');return {walk,color}}
function unshape(root,{walk,color}){let map=new Map([[root,color[0]]]),x=root,c=1;for(let i of walk){x=H[x][i];if(!map.has(x))map.set(x,color[c++])}ck(x===root&&c===color.length,'decode shape');return map}
function encode(C,A){let B=C.shell,J=new Set([...A,...B]),owner=new Map;for(let Q of comps(J))for(let x of Q)owner.set(x,Q);let assigned=new Set,seen=new Set([F]),q=[F],slot=0,code=[];for(let j=0;j<q.length;j++)for(let v of ext[q[j]])if(!seen.has(v)){seen.add(v);if(v<F){slot++;if(J.has(v)&&!assigned.has(v)){let Q=owner.get(v);code.push({slot,...shape(v,Q,B)});for(let w of Q)assigned.add(w)}}if(!B.has(v))q.push(v)}ck(assigned.size===J.size,'all roots discovered');return code}
function decode(code){let pending=new Map(code.map(c=>[c.slot,c])),assigned=new Map,seen=new Set([F]),q=[F],active=new Set([F]),A=new Set,B=new Set,slot=0;for(let j=0;j<q.length;j++)for(let v of ext[q[j]])if(!seen.has(v)){seen.add(v);if(v<F){slot++;if(pending.has(slot)){ck(!assigned.has(v),'duplicate root');for(let [u,t] of unshape(v,pending.get(slot))){ck(!assigned.has(u),'overlap');assigned.set(u,t)}pending.delete(slot)}if(assigned.get(v)===1){B.add(v);continue}if(assigned.get(v)===0)A.add(v)}q.push(v);active.add(v)}ck(!pending.size,'unused slots');return {active,A,B}}
function fill(C){let holes=new Set([...C.shell].filter(f=>H[f].every(j=>!C.shell.has(j)))),R=new Set([...C.shell].filter(f=>!holes.has(f))),Q=new Set([...C.active,...holes]),completed=component(R);ck(equal(Q,completed.active)&&equal(R,completed.shell),'saturation');return {Q,R,holes}}
const candidates=(Q,R)=>[...Q].filter(f=>f<F&&H[f].every(j=>!R.has(j)));
let seed=5123;const rnd=n=>{seed=(1664525*seed+1013904223)>>>0;return (seed>>>8)%n};
let enc=0,sat=0,isolated=0,independent=0,marks=0,repairs=0;
for(let k=0;k<70;k++){let blocked=new Set;for(let j=0;j<F;j++)if(rnd(1000)<(k%3===0?2:k%3===1?15:120))blocked.add(j);if(k%4===0){let f=rnd(F);for(let j of cubes[f][0].all)blocked.add(j)}
 let C=component(blocked);if(!C.connected)continue;let A=new Set([...C.active].filter(f=>f<F&&rnd(100)<(k%3===0?1:5))),D=decode(encode(C,A));ck(equal(D.active,C.active)&&equal(D.A,A)&&equal(D.B,C.shell),'colored BFS');enc++;marks+=A.size+C.shell.size;
 let J=new Set([...A,...C.shell]);for(let Q of comps(J))if(Q.size<=4)for(let f of Q){ck(cubes[f].some(c=>c.all.every(v=>v===f||!J.has(v))),'joint clean cube');repairs++}
 let {Q,R,holes}=fill(C);sat++;isolated+=holes.size;let p=candidates(Q,R);ck([...holes].every(j=>p.includes(j)),'old holes in P');
 for(let a=0;a<4;a++){let J=new Set;for(let f of p)if(rnd(100)<8&&H[f].every(v=>!J.has(v)))J.add(f);let block=new Set([...R,...J]),next=component(block);ck(next.connected&&equal(next.active,new Set([...Q].filter(f=>!J.has(f))))&&equal(next.shell,block),'independent removal');let r=fill(next);ck(equal(Q,r.Q)&&equal(R,r.R)&&equal(J,r.holes),'canonical roundtrip');independent++}}
let poly=0;for(let t=0;t<24;t++){let selected=[rnd(F)];while(selected.length<6){let x=selected[rnd(selected.length)],a=H[x][rnd(H[x].length)];if(!selected.includes(a))selected.push(a)}let edges=[];for(let i=0;i<6;i++)for(let j=i+1;j<6;j++)if(HS[selected[i]].has(selected[j]))edges.push([i,j]);let A=selected.map(()=>BigInt(1+rnd(11))),den=5n,sum=0n,ie=0n;
 for(let m=0;m<64;m++){if(edges.some(([i,j])=>(m>>i&1)&&(m>>j&1)))continue;let v=1n;for(let i=0;i<6;i++)v*=m>>i&1?A[i]:den-A[i];sum+=v}
 for(let m=0;m<1<<edges.length;m++){let bits=0,sign=1n;for(let k=0;k<edges.length;k++)if(m>>k&1){sign=-sign;bits|=1<<edges[k][0]|1<<edges[k][1]}let v=sign;for(let i=0;i<6;i++)v*=bits>>i&1?A[i]:den;ie+=v}ck(sum===ie,'signed reliability');poly++}
console.log(JSON.stringify({faces:F,edgeNeighborsH:geometry,sideRingAttachments:repair,coloredBFS:enc,coloredMarks:marks,cleanCubeWitnesses:repairs,saturations:sat,filledSingletons:isolated,independentRemovalRoundtrips:independent,signedPolynomials:poly,verdict:'PASS'}));
