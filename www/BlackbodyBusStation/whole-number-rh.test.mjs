// Tests whole-number-rh.js as software. It is not evidence for any line of the derivation: each line is an
// identity in symbols, and its proof for every budget is the Lean statement named beside it.
// What is tested: (1) the algebra reduces both sides of every line to one normal form; (2) the algebra can
// tell two different expressions apart (an instrument that cannot say "different" decides nothing);
// (3) the example at a budget of 2^1000000 units runs and its two readings add to the budget's.
//   npm install --prefix <dir> @descix/egpt-math-sdk@0.3.4-p2.1
//   node whole-number-rh.test.mjs <dir>
import { pathToFileURL, fileURLToPath } from 'url'; import path from 'path';
const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.join(process.argv[2] || '.', 'node_modules/@descix/egpt-math-sdk');
const { createEgptMathSdk } = await import(pathToFileURL(path.join(pkg, 'dist/index.js')));
const sdk = await createEgptMathSdk({
  wasmUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm_bg.wasm')).toString(),
  wasmModuleUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm.js')).toString() });
const { createBusStation } = await import(pathToFileURL(path.join(here, 'bus-station.js')));
const { wholeNumberRH } = await import(pathToFileURL(path.join(here, 'whole-number-rh.js')));
const B = createBusStation(sdk), A = B.algebra;
let checks = 0; const fails = []; const ok = (cond, what) => { checks++; if (!cond) fails.push(what); };

// (1) every line of the derivation: one normal form
const run = wholeNumberRH(B);
ok(run.derivation.length === 10, 'ten lines');
for (const x of run.derivation) ok(x.same && x.leftForm === x.rightForm, `${x.step}: ${x.leftForm} | ${x.rightForm}`);
ok(run.partOne && run.partTwo && run.holds, 'parts');

// (2) the algebra tells different expressions apart, and expands as algebra does
const [a, b, w, q] = ['a', 'b', 'w', 'q'].map(A.sym);
ok(!A.same(A.mul(w, A.sub(b, q)), A.add(A.mul(b, w), A.mul(w, q))), 'a wrong sign must give two forms');
ok(!A.same(A.mul(A.num(2), a), a), 'a wrong coefficient must give two forms');
ok(!A.same(A.mul(a, a), a), 'a wrong degree must give two forms');
ok(A.same(A.mul(A.add(a, b), A.add(a, b)), A.add(A.add(A.mul(a, a), A.mul(A.num(2), A.mul(a, b))), A.mul(b, b))), '(a+b)² expands');
ok(A.same(A.mul(a, b), A.mul(b, a)) && A.text(A.sub(a, a)) === '0', 'commutes; a − a is 0');

// (3) the example number: a budget of 2^1000000 energy units
for (const k of [0, 1, 3, 12, 24]) {
  const e = wholeNumberRH(B, { t: 1000000, k }).example;
  ok(e.sumIsBudget && e.asWholeNumbers && e.sum === '1000000·c(2)' && e.boxes === 1000001, `example, box ${k}: ${e.sum}`);
}
console.log(`${checks} checks, ${fails.length} failures`);
if (fails.length) { console.log(fails.join('\n')); process.exit(1); }
