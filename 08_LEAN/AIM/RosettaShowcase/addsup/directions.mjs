// Design aid, exact integers. NOT support for any claim. Three directions at the board level.
const choose = (n, k) => { if (k < 0n || k > n) return 0n; let r = 1n; for (let i = 1n; i <= k; i++) r = r * (n - k + i) / i; return r; };
// A. The cavity of three directions of t flips, parted by the TOTAL weight s, against the board of 3t flips.
let okA = true, nA = 0;
for (let t = 1n; t <= 14n; t++) for (let s = 0n; s <= 3n * t; s++) { let sum = 0n;
  for (let a = 0n; a <= t; a++) for (let b = 0n; b <= t; b++) sum += choose(t, a) * choose(t, b) * choose(t, s - a - b);
  nA++; if (sum !== choose(3n * t, s)) okA = false; }
console.log(`A. units of three directions at total weight s == box of 3t flips at s: ${nA} cases, all equal: ${okA}`);
// B. The three directions' meeting (all three weights equal) against the cube of the records: is there a one-cell step?
console.log('\nB. t, meeting3 = sum_j C(t,j)^3, 8^t*2 / (meeting3 * t * sqrt(3)) [-> pi if it tends to pi], and the three-term relation (t+1)^2 F(t+1) = (7t^2+7t+2) F(t) + 8 t^2 F(t-1)');
const F = t => { let s = 0n; for (let j = 0n; j <= t; j++) s += choose(t, j) ** 3n; return s; };
for (const t of [2n, 8n, 32n, 128n, 512n]) { const f = F(t);
  const v = Number(2n * 8n ** t * 10n ** 9n / (f * t)) / 1e9 / Math.sqrt(3);
  console.log(String(t).padStart(5), v.toFixed(8), (t+1n)**2n * F(t+1n) === (7n*t*t + 7n*t + 2n) * f + 8n*t*t * F(t-1n)); }
console.log('   (a relation of three levels with whole coefficients; no square-against-neighbours step, and a root of three beside pi)');
// C. The central box's own step, as counts of types the library has: C(2t+2,t+1) * (t+1) = C(2t,t) * 2 * (2t+1)
let okC = true; for (let t = 0n; t <= 400n; t++) if (choose(2n*t+2n, t+1n) * (t+1n) !== choose(2n*t, t) * 2n * (2n*t+1n)) okC = false;
console.log('\nC. central box step: C(2t+2,t+1)*(t+1) == C(2t,t)*2*(2t+1), t = 0..400:', okC);
// D. pi at one level, every factor a count: 2 * (records of 2t flips)^2 against pi_t * (central box)^2 * (boxes of the board of 2t flips)
//    and the part over at each level: P(t) = 2*16^t, Q(t) = C(2t,t)^2*(2t+1); P(t+1)*Q(t)*[(2t+1)(2t+3)] == Q(t+1)*P(t)*[(2t+1)(2t+3) + 1]
let okD = true; for (let t = 0n; t <= 300n; t++) { const P = x => 2n * 16n ** x, Q = x => choose(2n*x, x) ** 2n * (2n*x + 1n);
  if (P(t+1n) * Q(t) * ((2n*t+1n)*(2n*t+3n)) !== Q(t+1n) * P(t) * ((2n*t+1n)*(2n*t+3n) + 1n)) okD = false; }
console.log('D. the level step with its one cell, t = 0..300:', okD);
// E. where pi_t stands against pi: pi - pi_t against pi / (4t)  (the part still over at level t)
console.log('\nE. t, (pi - pi_t) * 4t / pi');
for (const t of [16n, 256n, 4096n]) { const pt = Number(2n * 16n ** t * 10n ** 15n / (choose(2n*t, t) ** 2n * (2n*t + 1n))) / 1e15; console.log(String(t).padStart(6), ((Math.PI - pt) * 4 * Number(t) / Math.PI).toFixed(5)); }
