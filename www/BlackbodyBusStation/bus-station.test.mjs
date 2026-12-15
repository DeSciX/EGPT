// Tests bus-station.js (on the SDK) against the BigInt reference, with a negative control.
//   npm install --prefix <dir> @descix/egpt-math-sdk@0.3.4-p2.1
//   node bus-station.test.mjs <dir>
import { createRequire } from 'module'; import { pathToFileURL, fileURLToPath } from 'url'; import path from 'path';
const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.join(process.argv[2] || '.', 'node_modules/@descix/egpt-math-sdk');
const require = createRequire(import.meta.url);
const { createEgptMathSdk } = await import(pathToFileURL(path.join(pkg, 'dist/index.js')));
const sdk = await createEgptMathSdk({
  wasmUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm_bg.wasm')).toString(),
  wasmModuleUrl: pathToFileURL(path.join(pkg, 'dist/wasm/egpt_math_sdk_wasm.js')).toString() });
const { createBusStation } = await import(pathToFileURL(path.join(here, 'bus-station.js')));
const REF = require(path.join(here, 'bus-station.reference.js'));
const B = createBusStation(sdk), s = x => x.toMathString();
let checks = 0; const fails = [];
const eq = (label, got, want) => { checks++; if (String(got) !== String(want)) fails.push(`${label}: got ${got} want ${want}`); };
const costs = { one: p => 1, family: p => p, odd: p => p * p - 7, length: p => p.toString(2).length };
for (let t = 0; t <= 40; t++) {
  const row = B.pascalRow(t), ref = REF.pascalRow(t);
  eq(`budget t=${t}`, s(B.boardUnits(t)), REF.boardUnits(t));
  ref.forEach((w, k) => {
    eq(`C(${t},${k})`, s(row[k]), w);
    eq(`record C(${t},${k})`, B.primeRecordOfBox(t, k).map(e => `${e.family}^${e.rides}`).join(' '), REF.primeRecordOfBox(t, k).map(e => `${e.family}^${e.rides}`).join(' '));
    eq(`read back C(${t},${k})`, s(B.numberOfRecord(B.primeRecordOfBox(t, k))), w);
    const u = B.unitConservation(B.boardUnits(t), row[k]), ur = REF.unitConservation(REF.boardUnits(t), w);
    eq(`unit t=${t} k=${k}`, [s(u.crossLeft), s(u.crossRight), u.holds], [ur.crossLeft, ur.crossRight, ur.holds]);
  });
  for (const [name, value] of Object.entries(costs)) {
    const a = B.statements(value, t), r = REF.statements(value, t);
    eq(`sums t=${t} ${name}`, [s(a.N), s(a.B), s(a.Q), s(a.M), s(a.covariance), s(a.variance), s(a.modesVariance)], [r.N, r.B, r.Q, r.M, r.covariance, r.variance, r.modesVariance]);
    eq(`holds t=${t} ${name}`, [a.conservationHolds, a.covarianceIsMinusVariance, a.equalSpreads], [true, true, true]);
  }
}
for (let N = 1; N <= 400; N++) for (const p of [2, 3, 5, 7, 11, 47]) {
  const a = B.planckOneBus(N, p), r = REF.planckOneBus(N, p);
  eq(`planck N=${N} p=${p}`, [s(a.rides), s(a.leftovers), a.digits.map(s).join('.'), s(a.total), a.holds], [r.rides, r.leftovers, r.digits.join('.'), r.total, true]);
}
// negative control: with a budget's information that is not the board's, conservation must fail
const c = B.statements(p => p, 6), wrong = sdk.EGPTMath.add(c.B, sdk.EGPTReal.ONE);
const controlFails = !B.equals(sdk.EGPTMath.add(c.Q, B.modes(wrong, c.L)), sdk.EGPTMath.multiply(c.B, c.N));
console.log(`@descix/egpt-math-sdk ${require(path.join(pkg, 'package.json')).version} backend ${sdk.activeMathBackend}`);
console.log(`${checks} checks, ${fails.length} failures; control (wrong budget) detected: ${controlFails}`);
fails.slice(0, 8).forEach(f => console.log('  FAIL ' + f));
process.exit(fails.length || !controlFails ? 1 : 0);
