// Exact controls for physical-translation adapter. Run node check_shifted_wilson_bank.mjs.
// 1+1 finite Z2 cylinder controls only, not continuum or nonabelian certificate.
const eq=(a,b,msg)=>{if(a!==b)throw Error(msg+": "+a+" != "+b)};
const mod=(x,n)=>((x%n)+n)%n;
const lift=(x,n)=>{x=mod(x,n);return 2*x>n?x-n:x};
let geom=0;
for(const P of [4,8,12,16])for(const D of [1,3,9]){
 const L=P*D;
 // all compactly supported delta weights on the strict fundamental cell;
 // both endpoints of the shift must be strict, including negative shifts.
 for(let k=-P;k<=P;k++)for(let a=-L/2+1;a<L/2;a++){
  const b=a+k*D;if(b<=-L/2||b>=L/2)continue;
  for(let r=0;r<L;r++){
   eq(Number(lift(r-k*D,L)===a),Number(lift(r,L)-k*D===a),"right-closed reindex");
   geom++;
  }
 }
}
// 1+1 periodic Z2 Wilson law with one spatial link; plaquette=s_t*s_{t+1}.
// All temporal links cancel from the plaquette and integrate to one.
const P=12;let Z=0n;
const terms=[{ts:[1],c:[1n,1n]},{ts:[1,2],c:[2n,-1n]}];
const conj=([a,b])=>[a,-b],add=([a,b],[c,d])=>[a+c,b+d],mul=([a,b],[c,d])=>[a*c-b*d,a*d+b*c],scale=([a,b],s)=>[a*s,b*s];
const zero=()=>[0n,0n];
const bank=Array.from({length:4},()=>Array.from({length:2},()=>Array.from({length:2},zero)));
const R=Array.from({length:6},zero);
let pairs=0;
for(let cfg=0;cfg<(1<<P);cfg++){
 const spin=t=>(cfg>>mod(t,P))&1 ? -1n:1n;
 let w=1n;for(let t=0;t<P;t++)if(spin(t)===spin(t+1))w*=2n;
 Z+=w;
 function evalF(sign,shift){
  let v=zero();for(const {ts,c} of terms){let s=1n;for(const t of ts)s*=spin(sign*t+shift);v=add(v,scale(c,s));}return v;
 }
 for(let k=0;k<R.length;k++)R[k]=add(R[k],scale(mul(conj(evalF(-1,0)),evalF(1,2*k)),w));
 for(let sh=0;sh<2;sh++)for(let i=0;i<2;i++)for(let j=0;j<2;j++){
   const a=2*i+sh,b=2*j+sh;
   // Independent explicit tied token/source sum, no evaluation of F.
   let val=zero();
   for(const u of terms)for(const v of terms){
    let product=1n;for(const t of u.ts)product*=spin(-t-a);for(const t of v.ts)product*=spin(t+b);
    val=add(val,scale(mul(conj(u.c),v.c),product));pairs++;
   }
   bank[sh][i][j]=add(bank[sh][i][j],scale(val,w));
 }
}
for(let sh=0;sh<2;sh++)for(let i=0;i<2;i++)for(let j=0;j<2;j++){
 const e=bank[sh][i][j],r=R[i+j+sh];eq(e[0],r[0],"Hankel real");eq(e[1],r[1],"Hankel imaginary");
}
for(let sh=0;sh<2;sh++){
 const a=bank[sh][0][0],b=bank[sh][1][1],c=bank[sh][0][1],d=bank[sh][1][0];
 eq(a[1],0n,"diag real");eq(b[1],0n,"diag real");eq(c[0],d[0],"Hermitian real");eq(c[1],-d[1],"Hermitian imag");
 if(a[0]<0n||b[0]<0n||a[0]*b[0]<c[0]*c[0]+c[1]*c[1])throw Error("PSD");
}
console.log({geometry_checks:geom,configurations:1<<P,explicit_tied_terms:pairs,partition:Z.toString(),R:R.map(r=>r.map(String)),verdict:"PASS"});
