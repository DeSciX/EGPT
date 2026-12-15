// Design aid, exact integers. NOT support for any claim.
// The density of states: modes n = (a, b, c), a, b, c >= 1 (standing waves), frequency f = c|n|/2L.
// Textbook: modes (two polarisations) with |n| in [r, r+1): pi r^2. Cube shell (largest direction): 2*(3r^2 - 3r + 1).
// pi as the exact rational of Newton's series, K terms: Num/Den (the library's PiSeries types' counts).
const choose = (n, k) => { let r = 1n; for (let i = 1n; i <= k; i++) r = r * (n - k + i) / i; return r; };
let Num = 3n, Den = 1n, odds = 1n;
for (let K = 0n; K < 40n; K++) { Num = Num * 16n * (2n*K+3n) + 3n * choose(2n*K+2n, K+1n) * odds; Den = Den * 16n * (2n*K+3n); odds *= (2n*K+3n); }
console.log('pi from the series, 40 terms:', (Number(Num * 10n**15n / Den) / 1e15));
const R = 160; const sq = new Int32Array(R * R * 4);
// count lattice points of the positive octant by squared radius
const byR = new Array(R + 1).fill(0); const cube = new Array(R + 1).fill(0);
for (let a = 1; a <= R; a++) for (let b = 1; b <= R; b++) for (let c = 1; c <= R; c++) {
  const s = a*a + b*b + c*c, r = Math.floor(Math.sqrt(s)); if (r <= R) byR[r]++;
  cube[Math.max(a, b, c)]++; }
console.log('\n r  sphere shell  cube shell  3r^2(faces)  sphere*6/faces  [-> pi = 3.14159]   6*sphere - pi*3r^2 (the part that must be an object)');
for (const r of [4, 8, 16, 32, 64, 100, 128, 150]) {
  const S = byR[r], F = 3 * r * r;
  console.log(String(r).padStart(3), String(S).padStart(10), String(cube[r]).padStart(10), String(F).padStart(10), (6 * S / F).toFixed(5).padStart(12), ''.padStart(22), (6 * S - Math.PI * F).toFixed(1).padStart(12)); }
// is the residual a clean polynomial in r (like the cube's -3r + 1)? fit against the smooth octant-shell formula
// smooth: (pi/2)(r^2 + r + 1/3) - (3 pi/4)(r + 1/2)*... ; test differences of consecutive residuals
console.log('\nresidual sphere(r) - [pi/2 (r^2+r+1/3) - (3pi/4)(2r+1)/2 + 3/4]  (zero or constant if the sphere shell were an exact polynomial count):');
const res = []; for (let r = 20; r <= 150; r++) res.push(byR[r] - (Math.PI/2 * (r*r + r + 1/3) - (3*Math.PI/8) * (2*r+1) + 0.75));
const mean = res.reduce((x, y) => x + y) / res.length, sd = Math.sqrt(res.reduce((x, y) => x + (y - mean) ** 2, 0) / res.length);
console.log('  r = 20..150: mean', mean.toFixed(2), ' spread (sd)', sd.toFixed(2), ' min', Math.min(...res).toFixed(1), ' max', Math.max(...res).toFixed(1));
console.log('  cube shell - (3r^2 - 3r + 1), r = 20..150: all zero:', [...Array(131).keys()].every(i => cube[i + 20] === 3*(i+20)**2 - 3*(i+20) + 1));
// constants: per unit frequency. n = 2 L f / c per direction. Cube faces with two polarisations: 6 n^2 dn = 6 (2L/c)^3 f^2 df = 48 V f^2 / c^3 df.
console.log('\nconstants per unit volume and frequency:  textbook 8 pi =', (8 * Math.PI).toFixed(4), '  cube faces 2 * 3 * 2^3 = 48,  ratio 48 / (8 pi) = 6 / pi =', (6 / Math.PI).toFixed(5));
