// Run the page's arithmetic against the archive without a browser dependency.
import {readFileSync} from 'node:fs';
import {runInNewContext} from 'node:vm';
import assert from 'node:assert/strict';
const read = path => readFileSync(new URL('../../'+path,import.meta.url),'utf8');
const html=read('web/h-primes.html');
const fields=Object.fromEntries([...html.matchAll(/ id="([^"]+)"/g)].map(m=>[m[1],{
  value:'0',style:{},replaceChildren(...nodes){this.nodes=nodes;}
}]));
const document={getElementById:id=>fields[id],createElement:()=>({})};
const cx={document};
runInNewContext(html.split('<script>')[1].split('</script>')[0],cx);
let checks=0;
for(const file of ['twins','close_pairs']){
  const lines=read('docs/research/prime-observations/pairs/'+file+'.csv').trim().split(/\r?\n/);
  const names=lines.shift().split(',');
  const col=names.findIndex(x=>x.endsWith('cube_edges'));
  for(const line of lines){
    const row=line.split(',');
    [fields.p.value,fields.q.value]=row;
    cx.render();
    assert.equal(fields.error.textContent,'');
    assert.equal(fields.cube.textContent.startsWith('24 '),row[col]==='24');
    checks++;
  }
}
const rows=read('docs/research/prime-observations/conics/orbits.csv').trim().split(/\r?\n/);
for(const row of rows.slice(1)){
  const [p,,,a,b,c,d,e]=row.split(',');
  const parts=[a,b,c,d,e].flatMap((n,i)=>Number(n)?[(n>1?n+' × ':'')+[4,6,8,12,24][i]]:[]);
  assert.equal(cx.orbit(+p),parts.join(' + '));
}
fields.p.value=25;
cx.render();
assert.equal(fields.pair.style.display,'none');
const path=JSON.parse(read('docs/research/prime-observations/prime23/results.json')).audit.remaining;
for(const [i,n] of path.entries()){
  fields.steps.value=i;
  fields.steps.oninput();
  assert.equal(parseInt(fields.remaining.textContent),n);
}
const tags=JSON.parse(read('docs/research/prime-observations/joint.json')).tags;
const values=[tags.untagged_extra,...[2,3,5].map(p=>tags.projective_tags[p].extra),tags.best_two_label_extra,0];
assert.deepEqual([...html.matchAll(/<option value="(\d+)"/g)].map(x=>+x[1]),values);
for (const value of values){
  fields.tag.value=value;
  fields.tag.onchange();
  assert.equal(parseInt(fields.extra.textContent),value);
}
console.log('PASS',checks,'pair rows,',rows.length-1,'conics, invalid input, path and tag controls');
