// Tests fluid-law.js as software. It is not evidence for any line of the derivation: each line is an
// identity in symbols, and its proof is the Lean statement named beside it.
// What is tested: (1) the algebra reduces both sides of every line to one normal form; (2) a line with a
// wrong sign or factor gives two forms; (3) the row of cells runs, tick after tick, with its books kept;
// (4) the row is a field at every tick it runs: each channel holds one unit or none.
//   npm install --prefix <dir> @descix/egpt-math-sdk@0.3.4-p2.1
//   node fluid-law.test.mjs <dir>
import { pathToFileURL, fileURLToPath } from 'url'; import path from 'path';
const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.join(process.argv[2] || '.', 'node_modules/@descix/egpt-math-sdk');
const { createEgptMathSdk } = await import(pathToFileURL(path.join(pkg, 'dist/index.js')));
const sdk = await createEgptMathSdk({
  wasmUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm_bg.wasm')).toString(),
  wasmModuleUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm.js')).toString() });
const { createBusStation } = await import(pathToFileURL(path.join(here, 'bus-station.js')));
const { fluidLaw } = await import(pathToFileURL(path.join(here, 'fluid-law.js')));
const B = createBusStation(sdk), A = B.algebra;
let checks = 0; const fails = []; const ok = (cond, what) => { checks++; if (!cond) fails.push(what); };

const run = fluidLaw(B);
ok(run.derivation.length === 12, 'twelve lines');
for (const x of run.derivation) ok(x.same && x.leftForm === x.rightForm, `${x.step}: ${x.leftForm} | ${x.rightForm}`);
ok(run.holds, 'the run holds');

// a wrong coefficient on the viscous term, and a wrong sign on the flux term, must give two forms
const [p, m, pB, mB, pA, mA] = ['p', 'm', 'pB', 'mB', 'pA', 'mA'].map(A.sym), n = A.num, add = A.add, sub = A.sub, mul = A.mul;
const lhs = mul(n(2), sub(sub(pB, mA), sub(p, m)));
const flux = sub(add(pB, mB), add(pA, mA)), lap = k => add(sub(sub(pB, mB), mul(n(k), sub(p, m))), sub(pA, mA));
ok(A.same(lhs, add(flux, lap(2))), 'the drift equation as stated');
ok(!A.same(lhs, add(flux, lap(1))), 'a wrong factor on the viscous term must give two forms');
ok(!A.same(lhs, add(A.neg(flux), lap(2))), 'a wrong sign on the flux term must give two forms');

// the row of cells, followed for 24 ticks: every cell's equation, the count and the drift kept
let state = {};
for (let k = 0; k < 24; k++) {
  const e = fluidLaw(B, state).example;
  ok(e.holds, `tick ${k}: every cell, and the books`);
  ok(e.units === 12 && e.drift === 2, `tick ${k}: ${e.units} units, drift ${e.drift}`);
  ok(e.cells.every(c => (c.forward === 0 || c.forward === 1) && (c.back === 0 || c.back === 1)),
    `tick ${k}: every channel holds one unit or none`);
  state = e.next;
}
console.log(`${checks} checks, ${fails.length} failures`);
if (fails.length) { console.log(fails.join('\n')); process.exit(1); }
