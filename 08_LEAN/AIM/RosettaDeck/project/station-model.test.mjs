import {createRequire} from 'node:module';
import test from 'node:test';
import assert from 'node:assert/strict';
const require=createRequire(import.meta.url);
const M=require('./station-model.js');
test('four-fold row, total and occupied-unit reading',()=>{
 const d=M.distribution(4);assert.deepEqual(d.row,[1n,4n,6n,4n,1n]);
 assert.equal(d.total,16n);assert.equal(d.groups,5);assert.equal(d.occupiedUnits,32n);
});
test('ten-fold example agrees with the slides',()=>{
 const d=M.distribution(10);assert.deepEqual(d.row,[1n,10n,45n,120n,210n,252n,210n,120n,45n,10n,1n]);
 assert.equal(d.total,1024n);assert.equal(d.occupiedUnits,5120n);assert.equal(M.multichoose(7,4),210n);
});
test('examples agree with independently counted binary words',()=>{
 for(let y=0;y<=10;y++){
  const counts=Array(y+1).fill(0n);
  for(let n=0;n<2**y;n++){let k=0;for(let j=0;j<y;j++) k+=(n>>j)&1;counts[k]++;}
  assert.deepEqual(M.distribution(y).row,counts);
 }
});
test('renaming preserves counts and the original object',()=>{
 const d=M.distribution(4);for(const name of ['station','stats','code']) assert.deepEqual(M.view(d,name).map(x=>x.count),d.row);
 assert.ok(Object.isFrozen(d));assert.ok(Object.isFrozen(d.row));
});
test('all sixteen display cells return through the two maps',()=>{
 for(let n=0;n<16;n++){const {x,y}=M.coordinates(n);assert.equal(M.cellAt(x,y),n);}
 assert.deepEqual(M.coordinates(11),{x:2,y:3});
});
test('binding rejects ignored and changed parameters, even at coincident values',()=>{
 assert.equal(M.binding(2,4,'same').accepted,true);
 assert.equal(M.binding(2,4,'ignore').accepted,false);
 assert.equal(M.binding(2,4,'change').accepted,false);
 assert.equal(M.binding(1,0,'ignore').accepted,false);
});
test('bad display inputs are rejected',()=>{
 for(const n of [-1,1.5,NaN,Infinity]) assert.throws(()=>M.distribution(n));
 assert.throws(()=>M.distribution(1025));assert.throws(()=>M.coordinates(16));
 assert.throws(()=>M.cellAt(4,0));assert.throws(()=>M.view(M.distribution(1),'unknown'));
});
test('large example retains whole counts',()=>{
 assert.equal(M.distribution(100).total,2n**100n);
});

test('equal groups conserve balls and recursive recipes reconstruct every count',()=>{
 for(let n=2;n<=64;n++){
  const d=M.discoverCount(n);assert.equal(d.trials.length,n-2);
  for(const t of d.trials)assert.equal(t.groups*t.size+t.remainder,n);
  assert.equal(d.recipe.reduce((a,b)=>a*b,1),n);
  for(const atom of d.recipe)assert.equal(M.discoverCount(atom).newLabel,true);
  const divisors=Array.from({length:n},(_,i)=>i+1).filter(i=>n%i===0);
  assert.equal(d.newLabel,divisors.length===2);
 }
 assert.deepEqual(M.countRecipe(1),[]);assert.deepEqual(M.countRecipe(12),[2,2,3]);
 assert.throws(()=>M.grouping(3,1));assert.throws(()=>M.discoverCount(1));
});

test('station adapter retains the exact source and every ordered occurrence',()=>{
 for(let n=2;n<=64;n++){
  const record=Object.freeze({...M.discoverCount(n),picture:'retained picture '+n});
  const v=M.stationView(record);assert.strictEqual(M.stationSource(v),record);
  assert.deepEqual(v.parts.map(t=>t.family),record.recipe);
  const recovered=v.buses.flatMap(b=>b.tickets).sort((a,b)=>a.index-b.index);
  recovered.forEach((part,i)=>assert.strictEqual(part,v.parts[i]));
 }
 const v=M.stationView({count:9,recipe:[3,3],picture:'nine balls'});
 assert.equal(v.buses.length,1);assert.equal(v.buses[0].tickets.length,2);
});
