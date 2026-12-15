// Design aid. NOT support for any claim. The paper's count of M units in N boxes, W = C(N+M-1, M), written
// as factorials; Stirling's step as the paper takes it (n ln n - n kept, sqrt(2 pi n) dropped); what is over.
const choose = (n, k) => { if (k < 0n || k > n) return 0n; let r = 1n; for (let i = 1n; i <= k; i++) r = r * (n - k + i) / i; return r; };
const piT = t => [2n * 16n ** t, choose(2n*t, t) ** 2n * (2n*t + 1n)];              // pi_t = num/den, the level line
// 1. The balanced case, M = N - 1 = t: W is the central box of 2t flips. The paper's kept form is
//    (2t)^(2t) / (t^t t^t) = 4^t. EXACT: 2 * (kept)^2 = pi_t * (2t + 1) * W^2, i.e. (kept/W)^2 = pi_t (t + 1/2).
let ok1 = true; for (let t = 1n; t <= 300n; t++) { const W = choose(2n*t, t), [pn, pd] = piT(t);
  if (2n * (4n ** t) ** 2n * pd !== pn * (2n*t + 1n) * W * W) ok1 = false; }
console.log('1. balanced, M = N - 1 = t: 2 * kept^2 * den(pi_t) == num(pi_t) * (2t+1) * W^2, t = 1..300:', ok1);
console.log('   so (kept / exact)^2 = pi_t * (t + 1/2).  With t = f^2 that is pi f^2 with a part over:');
for (const t of [4n, 16n, 64n, 256n, 1024n]) { const [pn, pd] = piT(t); const v = Number(pn * (2n*t+1n) * 10n**9n / (2n * pd)) / 1e9;
  console.log('   t =', String(t).padStart(5), ' (kept/exact)^2 =', v.toFixed(5).padStart(12), '  pi t =', (Math.PI * Number(t)).toFixed(5).padStart(12), '  over =', (v - Math.PI * Number(t)).toFixed(5), '  [pi/4 = 0.78540]'); }
// 2. Off the centre by d: the box against the central box is a product of exact rates (the library's box rate):
//    C(2t, t+d) * prod_{i=1..d}(t+i) == C(2t, t) * prod_{i=1..d}(t-i+1). The smooth form of that ratio is exp(-d^2/t).
let ok2 = true; for (let t = 2n; t <= 60n; t++) for (let d = 1n; d <= t; d++) { let up = 1n, dn = 1n; for (let i = 1n; i <= d; i++) { up *= (t + i); dn *= (t - i + 1n); }
  if (choose(2n*t, t + d) * up !== choose(2n*t, t) * dn) ok2 = false; }
console.log('\n2. off the centre: box(t+d) * prod(t+i) == central * prod(t-i+1), all t <= 60, d <= t:', ok2);
console.log('   t = 256: d, exact ratio box/central, exp(-d^2/t), ratio of the two');
{ const t = 256n, c = choose(2n*t, t); for (const d of [4n, 8n, 16n, 32n]) { const r = Number(choose(2n*t, t+d) * 10n**12n / c) / 1e12, s = Math.exp(-Number(d*d) / 256); console.log('  ', String(d).padStart(3), r.toFixed(8), s.toFixed(8), (r / s).toFixed(6)); } }
// 3. Any N, M: exact W against the paper's kept form (N+M)^(N+M) / (N^N M^M), and the dropped factor in Stirling's own form.
const lf = n => { let s = 0; for (let i = 2; i <= n; i++) s += Math.log(i); return s; };
console.log('\n3. N, M, (kept/exact)^2, 2 pi M N / (N + M) * (N + M)^2 / N^2 [Stirling\'s dropped factors, squared], ratio');
for (const [N, M] of [[64, 64], [64, 16], [64, 256], [256, 32], [1024, 1024], [1024, 64]]) {
  const lW = lf(N + M - 1) - lf(M) - lf(N - 1), lK = (N + M) * Math.log(N + M) - N * Math.log(N) - M * Math.log(M);
  const r2 = Math.exp(2 * (lK - lW)), s2 = 2 * Math.PI * M * N / (N + M) * ((N + M) / N) ** 2;
  console.log('  ', String(N).padStart(5), String(M).padStart(5), r2.toFixed(3).padStart(12), s2.toFixed(3).padStart(12), (r2 / s2).toFixed(5)); }
console.log('   (the paper also sets N + M - 1 to N + M and N - 1 to N: the one bar; that is the factor ((N+M)/N)^2 here)');
