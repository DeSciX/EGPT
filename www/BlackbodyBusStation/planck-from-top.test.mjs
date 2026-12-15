// Tests planck-from-top.js (on the SDK) against an independent BigInt count, with a negative control.
// A software test of the page's code: it supports no mathematical statement (those are the Lean
// statements named in planck-from-top.js).
//   npm install --prefix <dir> @descix/egpt-math-sdk@0.3.4-p2.1
//   node planck-from-top.test.mjs <dir>
import { createRequire } from 'module'; import { pathToFileURL, fileURLToPath } from 'url'; import path from 'path';
const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.join(process.argv[2] || '.', 'node_modules/@descix/egpt-math-sdk');
const require = createRequire(import.meta.url);
const { createEgptMathSdk } = await import(pathToFileURL(path.join(pkg, 'dist/index.js')));
const sdk = await createEgptMathSdk({
  wasmUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm_bg.wasm')).toString(),
  wasmModuleUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm.js')).toString() });
const { createPlanckFromTop } = await import(pathToFileURL(path.join(here, 'planck-from-top.js')));
const P = createPlanckFromTop(sdk), s = x => x.toMathString();
let checks = 0; const fails = [];
const eq = (label, got, want) => { checks++; if (String(got) !== String(want)) fails.push(`${label}: got ${got} want ${want}`); };

// the reference: count tuples by brute force, in BigInt, with no shared code
function refTuples(C, E) {
  const out = []; const go = (i, left, acc) => {
    if (i === C.length) { if (left === 0) out.push(acc); return; }
    for (let k = 0; k * C[i] <= left; k++) go(i + 1, left - k * C[i], [...acc, k]);
  }; go(0, E, []); return out;
}
const cavities = [[1], [2], [1, 1], [1, 2], [2, 3], [1, 2, 3], [1, 1, 1, 1], [2, 2, 5], [3, 4, 5, 7], [1, 2, 3, 4, 5, 6]];
for (const C of cavities) for (let E = 0; E <= 14; E++) {
  const t = P.fromTop(C, E), ref = refTuples(C, E);
  eq(`omega ${C} E=${E}`, s(t.omega), BigInt(ref.length));
  eq(`listing ${C} E=${E}`, t.arrangements.map(a => a.join('.')).sort().join(' '), ref.map(a => a.join('.')).sort().join(' '));
  let carried = 0n;
  C.forEach((f, i) => {
    const rides = ref.reduce((a, r) => a + BigInt(r[i]), 0n); carried += BigInt(f) * rides;
    eq(`rides ${C} E=${E} mode ${i}`, s(t.byMode[i].rides), rides);
    eq(`slots add ${C} E=${E} mode ${i}`, s(t.byMode[i].fromSlots), rides);
    t.byMode[i].slots.forEach(x => {
      const held = BigInt(ref.filter(r => r[i] > x.slot).length);
      const left = E - (x.slot + 1) * f, smaller = left >= 0 ? BigInt(refTuples(C, left).length) : 0n;
      eq(`held ${C} E=${E} mode ${i} slot ${x.slot}`, [s(x.held), s(x.smaller), x.holds], [held, smaller, true]);
    });
  });
  eq(`books ${C} E=${E}`, [s(t.books.spent), s(t.books.carried), t.books.holds, t.holds], [BigInt(E) * BigInt(ref.length), carried, true, true]);
}
// negative control: the slot law with the wrong shift (j rides set aside in place of j + 1) must fail
const C0 = [1, 2, 3], E0 = 9, tab = P.omegaTable(C0, E0);
const controlFails = !P.equals(P.heldFam(C0, E0, 1, 1), tab[E0 - 1 * C0[1]]);
console.log(`@descix/egpt-math-sdk ${require(path.join(pkg, 'package.json')).version} backend ${sdk.activeMathBackend}`);
console.log(`${checks} checks, ${fails.length} failures; control (wrong shift) detected: ${controlFails}`);
fails.slice(0, 8).forEach(f => console.log('  FAIL ' + f));
process.exit(fails.length || !controlFails ? 1 : 0);
