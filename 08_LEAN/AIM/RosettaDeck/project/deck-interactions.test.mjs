// DOM-shaped harness: validates event wiring and state; not a browser/layout test.
import {test} from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
const dir=new URL('./',import.meta.url);
function harness(){
 const meta=JSON.parse(fs.readFileSync(new URL('deck.json',dir),'utf8'));
 const nodes=new Map();
 function node(id){if(!nodes.has(id))nodes.set(id,{id,value:'',textContent:'',innerHTML:'',hidden:false,style:{},listeners:{},attrs:{},addEventListener(e,f){this.listeners[e]=f;},setAttribute(k,v){this.attrs[k]=v;}});return nodes.get(id);}
 for(const id of meta.order){
  const source=fs.readFileSync(new URL('slides/'+id+'.html',dir),'utf8');
  for(const match of source.matchAll(/id="([^"]+)"/g))node(match[1]);
 }
 for(const id of ['stage','position','previous','next','notes'])node(id);
 for(const [id,v] of Object.entries({'prime-count':'3','prime-group':'2',vocabulary:'station','cell-choice':'11','budget-c':'2','budget-t':'4','budget-mode':'same','fold-choice':'4'}))node(id).value=v;
 const sections=meta.order.map(node);const classes=new Set(),events={};
 const ctx={console,innerWidth:1440,innerHeight:900,location:{hash:''},history:{replaceState(a,b,h){ctx.location.hash=h;}},addEventListener(e,f){events[e]=f;},document:{getElementById:id=>nodes.get(id),querySelectorAll:()=>sections,body:{classList:{toggle(k){classes.has(k)?classes.delete(k):classes.add(k);},contains:k=>classes.has(k)}}}};
 vm.createContext(ctx);
 for(const f of ['station-model.js','deck-interactions.js'])vm.runInContext(fs.readFileSync(new URL(f,dir),'utf8'),ctx);
 return {nodes,node,sections,ctx,events};
}
test('all slides initialize; controls update shared views',()=>{
 const h=harness();assert.equal(h.sections.filter(s=>!s.hidden).length,1);
 assert.match(h.node('station-totals').textContent,/16 complete events/);
 h.node('vocabulary').value='code';h.node('vocabulary').listeners.change();assert.match(h.node('station-views-content').innerHTML,/Entry 0/);
 h.node('cell-choice').value='15';h.node('cell-choice').listeners.input();assert.match(h.node('roundtrip-result').textContent,/\(3, 3\)/);
 h.node('budget-mode').value='change';h.node('budget-mode').listeners.input();assert.match(h.node('budget-result').textContent,/REJECTED/);
 h.node('fold-choice').value='10';h.node('fold-choice').listeners.input();assert.match(h.node('model-result').textContent,/1024/);assert.match(h.node('model-result').textContent,/5120/);
});
test('navigation, notes and keyboard preserve a single active slide',()=>{
 const h=harness();h.node('next').onclick();assert.equal(h.ctx.location.hash,'#rh-opening');
 h.node('notes').onclick();assert.equal(h.node('notes').attrs['aria-pressed'],'true');
 h.events.keydown({target:{tagName:'BODY'},key:'ArrowRight',preventDefault(){}});assert.equal(h.ctx.location.hash,'#champollion');
 h.events.keydown({target:{tagName:'INPUT'},key:'ArrowRight',preventDefault(){}});assert.equal(h.ctx.location.hash,'#champollion');
 for(let i=0;i<100;i++)h.node('next').onclick();assert.equal(h.ctx.location.hash,'#close');assert.equal(h.node('next').disabled,true);
 assert.equal(h.sections.filter(s=>!s.hidden).length,1);
});

test('equal-group workshop preserves counts while rotating and discovers labels',()=>{
 const h=harness();assert.match(h.node('prime-fit').textContent,/1 full group of 2 \+ 1 left over = 3/);
 h.node('prime-discover').onclick();assert.match(h.node('prime-discovery-result').textContent,/New prime label: 3/);
 const before=h.node('prime-arrangement').innerHTML;h.node('prime-rotate').onclick();assert.notEqual(h.node('prime-arrangement').innerHTML,before);
 assert.match(h.node('prime-fit').textContent,/left over = 3/);
 h.node('prime-count').value='9';h.node('prime-group').value='3';h.node('prime-group').listeners.input();
 assert.match(h.node('prime-fit').textContent,/3 full groups of 3 \+ 0 left over = 9/);
 h.node('prime-discover').onclick();assert.match(h.node('prime-discovery-result').textContent,/3 × 3/);
 assert.match(h.node('prime-discovery-result').textContent,/No new prime label/);
 h.node('prime-count').value='2';h.node('prime-group').value='2';h.node('prime-count').listeners.input();h.node('prime-discover').onclick();
 assert.match(h.node('prime-discovery-result').textContent,/New prime label: 2/);
});

test('every drawable grouping and rotation keeps exactly its input balls',()=>{
 const h=harness();
 for(let n=3;n<=16;n++)for(let g=2;g<n;g++){
  h.node('prime-count').value=String(n);h.node('prime-group').value=String(g);
  h.node('prime-group').listeners.input();
  for(let r=0;r<4;r++){
   assert.equal((h.node('prime-arrangement').innerHTML.match(/<circle /g)||[]).length,n);
   h.node('prime-rotate').onclick();
  }
 }
});

test('student carries the exact arrangement into the station and renames it',()=>{
 const h=harness();h.node('prime-count').value='12';h.node('prime-group').value='3';h.node('prime-group').listeners.input();
 h.node('prime-rotate').onclick();const picture=h.node('prime-arrangement').innerHTML;
 h.node('prime-discover').onclick();assert.equal(h.node('prime-carry').disabled,false);
 h.node('prime-carry').onclick();assert.equal(h.ctx.location.hash,'#station-introduction');
 assert.equal(h.node('station-carried-picture').innerHTML,picture);
 assert.match(h.node('station-carried-summary').textContent,/Same 12 balls. Same recipe: 2 × 2 × 3/);
 h.node('station-rename').onclick();assert.equal(h.node('station-carried-picture').innerHTML,picture);
 assert.match(h.node('station-bus-families').innerHTML,/Bus 2/);assert.match(h.node('station-bus-families').innerHTML,/2 ticket parts/);
 assert.match(h.node('station-bus-families').innerHTML,/Bus 3/);
 h.node('station-nine').onclick();assert.match(h.node('station-carried-summary').textContent,/Same 9 balls/);
 assert.equal((h.node('station-ticket-parts').innerHTML.match(/data-occurrence/g)||[]).length,2);
});
