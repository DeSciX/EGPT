// Design aid, exact integers (BigInt). NOT support for any claim: it shows which identities to state.
// One mode of the cavity holds the station's N = 2^u units. A mode on shell C is the class of C levels
// over the atom p: q = p^C values. Legendre in base q: N = (q-1)*inst + digits.
const inst = (N, q) => { let s = 0n, m = N / q; while (m > 0n) { s += m; m /= q; } return s; };
const digits = (N, q) => { let s = 0n; while (N > 0n) { s += N % q; N /= q; } return s; };
let bad = 0, n = 0;
for (const p of [2n, 3n, 5n, 7n]) for (let u = 1n; u <= 40n; u++) for (let C = 1n; C <= 12n; C++) {
  const N = 2n ** u, q = p ** C; n++;
  if (N !== (q - 1n) * inst(N, q) + digits(N, q)) bad++;
}
console.log(`A. units = (q-1)*instances + digits, q = p^C: ${n} cases, ${bad} do not add up`);
// B. the textbook's mean occupation 1/(e^x - 1) with e^x = q: N/(q-1) = inst + digits/(q-1), exactly
console.log('\nB. p = 2, N = 2^20: shell C, q, instances, digits, [N - digits == (q-1)*inst]');
{ const N = 2n ** 20n; for (let C = 1n; C <= 22n; C++) { const q = 2n ** C;
    console.log(String(C).padStart(3), String(q).padStart(9), String(inst(N, q)).padStart(9), String(digits(N, q)).padStart(8), N - digits(N, q) === (q - 1n) * inst(N, q)); } }
// C. the spectrum: modes on shell C (cube) times the cost-energy of a mode. Cost of the class of C
// levels is C times the cost of the atom, so the energy in units of c(p) is C * inst.
console.log('\nC. p = 2, N = 2^20, three directions: C, shell 3C^2+3C+1, faces 3C^2, faces*C*inst (exact), textbook faces*C*N/(q-1) (float), difference = faces*C*digits/(q-1)');
{ const N = 2n ** 20n; let peak = [0n, 0n];
  for (let C = 1n; C <= 22n; C++) { const q = 2n ** C, f = 3n * C * C, e = f * C * inst(N, q);
    if (e > peak[1]) peak = [C, e];
    const tb = Number(f * C * N) / Number(q - 1n), diff = Number(f * C * digits(N, q)) / Number(q - 1n);
    console.log(String(C).padStart(3), String(3n*C*C+3n*C+1n).padStart(6), String(f).padStart(6), String(e).padStart(12), tb.toFixed(2).padStart(14), diff.toFixed(2).padStart(10), Math.abs(Number(e) + diff - tb) < 1e-6 * tb + 1e-6); }
  console.log('peak shell (exact energy):', peak[0].toString(), ' textbook x^3/(e^x-1) peaks at x = 2.82, x = C ln 2 -> C =', (2.821439 / Math.LN2).toFixed(2)); }
// D. the cut-off: shells with q > N hold no instance; all N units are digits there
{ const N = 2n ** 20n; console.log('\nD. first shell with no instance at N = 2^20, p = 2:', [...Array(30).keys()].map(BigInt).find(C => C > 0n && inst(N, 2n ** C) === 0n)?.toString(), '(the writing of N in base 2 has 21 places)'); }
// E. equipartition in units: every mode holds exactly N units: sum over shells of shell*N = cavity*N
{ const side = 16n, N = 2n ** 20n; let s = 0n; for (let m = 0n; m < side; m++) s += ((side - m) ** 3n - (side - m - 1n) ** 3n) * N;
  console.log('\nE. cavity of side 16, three directions: sum over shells of shell*N == side^3 * N:', s === side ** 3n * N); }
