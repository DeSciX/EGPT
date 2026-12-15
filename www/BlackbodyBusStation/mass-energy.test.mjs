// Tests mass-energy.js as software. It is not evidence for any line of the derivation: each line is an
// identity in symbols, and its proof is the Lean statement named beside it.
// What is tested: (1) the algebra reduces both sides of every line to one normal form; (2) a line with a
// wrong sign or factor gives two forms; (3) the one-axis record runs for every split of the hops.
//   npm install --prefix <dir> @descix/egpt-math-sdk@0.3.4-p2.1
//   node mass-energy.test.mjs <dir>
import { pathToFileURL, fileURLToPath } from 'url'; import path from 'path';
const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.join(process.argv[2] || '.', 'node_modules/@descix/egpt-math-sdk');
const { createEgptMathSdk } = await import(pathToFileURL(path.join(pkg, 'dist/index.js')));
const sdk = await createEgptMathSdk({
  wasmUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm_bg.wasm')).toString(),
  wasmModuleUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm.js')).toString() });
const { createBusStation } = await import(pathToFileURL(path.join(here, 'bus-station.js')));
const { massEnergy } = await import(pathToFileURL(path.join(here, 'mass-energy.js')));
const B = createBusStation(sdk), A = B.algebra;
let checks = 0; const fails = []; const ok = (cond, what) => { checks++; if (!cond) fails.push(what); };

const run = massEnergy(B);
ok(run.derivation.length === 6, 'six lines');
for (const x of run.derivation) ok(x.same && x.leftForm === x.rightForm, `${x.step}: ${x.leftForm} | ${x.rightForm}`);

const [f, g] = ['f', 'g'].map(A.sym);
const lhs = A.sub(A.mul(A.add(f, g), A.add(f, g)), A.mul(A.sub(f, g), A.sub(f, g)));
ok(!A.same(lhs, A.mul(A.num(2), A.mul(f, g))), 'a wrong factor must give two forms');
ok(!A.same(A.add(A.mul(A.add(f, g), A.add(f, g)), A.mul(A.sub(f, g), A.sub(f, g))), A.mul(A.num(4), A.mul(f, g))), 'a wrong sign must give two forms');

for (let fwd = 0; fwd <= 24; fwd++) { const e = massEnergy(B, { N: 24, forward: fwd }).example; ok(e.holds && e.budgetSq === '576' && e.atRest === (fwd === 12) && e.betweenSq === String((2 * fwd - 24) ** 2) && e.withinSq === String(4 * fwd * (24 - fwd)), `record with ${fwd} forward: ${e.betweenSq} + ${e.withinSq}`); }
console.log(`${checks} checks, ${fails.length} failures`);
if (fails.length) { console.log(fails.join('\n')); process.exit(1); }
