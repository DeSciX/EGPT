/* Teaching calculations only. Lean's source remains the proof owner. */
(function (root) {
  'use strict';
  function whole(n, name) {
    if (!Number.isSafeInteger(n) || n < 0) throw new RangeError(name + ' must be a nonnegative safe integer');
  }
  function multichoose(boxes, units) {
    whole(boxes, 'boxes'); whole(units, 'units');
    if (units === 0) return 1n;
    if (boxes === 0) return 0n;
    const k = Math.min(units, boxes - 1);
    const n = BigInt(boxes) + BigInt(units) - 1n;
    let result = 1n;
    for (let i = 1; i <= k; i++) result = result * (n - BigInt(k) + BigInt(i)) / BigInt(i);
    return result;
  }
  function distribution(folds) {
    whole(folds, 'folds');
    if (folds > 1024) throw new RangeError('Teaching display supports at most 1024 folds');
    const row = Object.freeze(Array.from({length: folds + 1}, (_, k) => multichoose(folds-k+1, k)));
    return Object.freeze({folds, row, groups: row.length,
      total: row.reduce((a,b) => a+b, 0n),
      occupiedUnits: row.reduce((a,b,k) => a + BigInt(k)*b, 0n)});
  }
  const words = Object.freeze({station: ['Bus group','passengers'], stats: ['Class','events'], code: ['Entry','instances']});
  function view(model, vocabulary) {
    if (!Object.hasOwn(words,vocabulary)) throw new RangeError('Unknown vocabulary');
    const [group,instance] = words[vocabulary];
    return model.row.map((count,index) => ({label: group+' '+index, instance, index, count}));
  }
  function coordinates(cell) {
    whole(cell,'cell'); if(cell>15) throw new RangeError('Cell outside the 16-place picture');
    return {x: Math.floor(cell/4), y: cell%4};
  }
  function cellAt(x,y) {
    whole(x,'x');whole(y,'y');if(x>3||y>3) throw new RangeError('Coordinate outside the picture');
    return 4*x+y;
  }
  function binding(C,t,mode) {
    whole(C,'C');whole(t,'t');
    if (!['same','ignore','change'].includes(mode)) throw new RangeError('Unknown binding');
    const parentC = mode==='ignore' ? 1 : C;
    const parentT = mode==='change' ? t+1 : t;
    // This tests the declared parameter binding, not accidental equality at one value.
    return {accepted: mode==='same', C,t,parentC,parentT,folds: BigInt(C)*BigInt(t),
      reason: mode==='same' ? 'Parent preserves the child’s parameters.' : mode==='ignore' ? 'C is ignored by the parent binding.' : 'The parent replaces t with t + 1.'};
  }
  // Finite equal-group workshop. No prime list is supplied.
  function grouping(count, size) {
    whole(count,'count'); whole(size,'group size');
    if(count<2 || count>64 || size<2 || size>=count) throw new RangeError('Use 2..64 balls and a smaller group of at least two');
    const groups=Math.floor(count/size), remainder=count%size;
    return {count,size,groups,remainder,fits:groups>=2 && remainder===0};
  }
  function countRecipe(count) {
    whole(count,'count'); if(count<1 || count>64) throw new RangeError('Count must be 1..64');
    if(count===1) return [];
    for(let size=2;size<count;size++) {
      const trial=grouping(count,size);
      if(trial.fits) return [...countRecipe(size),...countRecipe(trial.groups)].sort((a,b)=>a-b);
    }
    return [count];
  }
  function discoverCount(count) {
    whole(count,'count'); if(count<2 || count>64) throw new RangeError('Count must be 2..64');
    const trials=Array.from({length:count-2},(_,i)=>grouping(count,i+2));
    return {count,trials,newLabel:!trials.some(t=>t.fits),recipe:countRecipe(count)};
  }
  // An adapter over an existing labelled record. No recounting or factoring here.
  function stationView(record) {
    const parts=Object.freeze(record.recipe.map((family,index)=>Object.freeze({family,index})));
    const families=new Map();
    for(const part of parts){if(!families.has(part.family))families.set(part.family,[]);families.get(part.family).push(part);}
    const buses=Object.freeze([...families].map(([family,tickets])=>Object.freeze({family,tickets:Object.freeze(tickets)})));
    return Object.freeze({source:record,parts,buses});
  }
  function stationSource(view){return view.source;}
  const api=Object.freeze({multichoose,distribution,view,coordinates,cellAt,binding,grouping,countRecipe,discoverCount,stationView,stationSource});
  if(typeof module!=='undefined' && module.exports) module.exports=api;
  root.StationModel=api;
})(typeof globalThis!=='undefined'?globalThis:this);
