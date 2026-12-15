// Design aid. NOT support for any claim. Question: is pi at the level of the BOARD (records parted by
// weight: the binomial, the normal distribution's count) and the cube at the level of the UNITS?
// A. The central box against the square of the records, exact integers (Wallis):
//    2 * 16^t = pi_t * C(2t,t)^2 * (2t+1), pi_t rising to pi; one level on, the exact step is
//    (2t+2)^2 = (2t+1)(2t+3) + 1 : a square against the product of its neighbours, ONE cell over.
const choose = (n, k) => { let r = 1n; for (let i = 1n; i <= k; i++) r = r * (n - k + i) / i; return r; };
console.log('A. t, 2*16^t / (C(2t,t)^2 (2t+1)), and the exact step num(t+1)*den(t) vs den(t+1)*num(t)');
let ok = true;
for (const t of [1n, 2n, 4n, 8n, 16n, 64n, 256n, 1024n, 4096n]) {
  const num = 2n * 16n ** t, den = choose(2n*t, t) ** 2n * (2n*t + 1n);
  const num1 = 2n * 16n ** (t+1n), den1 = choose(2n*t+2n, t+1n) ** 2n * (2n*t + 3n);
  // ratio of consecutive terms is (2t+2)^2 / ((2t+1)(2t+3)), exactly
  const step = num1 * den * (2n*t+1n) * (2n*t+3n) === den1 * num * (2n*t+2n) ** 2n; ok = ok && step;
  console.log(String(t).padStart(5), (Number(num * 10n**12n / den) / 1e12).toFixed(10), step, ' square - neighbours =', ((2n*t+2n)**2n - (2n*t+1n)*(2n*t+3n)).toString()); }
console.log('   every step exact:', ok, '  (pi = 3.1415926536)');
// B. Three directions at the board level. A unit of the cube of side 2^t is three records of t flips;
//    its mode is the three weights. Units by the SPHERE shell of the weights about the centre, against
//    the smooth form 8^t * 4 pi r^2 * (2/(pi t))^(3/2) * exp(-2 r^2 / t).
const t = 256, lg = new Float64Array(t + 2); for (let i = 1; i <= t + 1; i++) lg[i] = lg[i-1] + Math.log(i);
const lc = j => lg[t] - lg[j] - lg[t - j] - t * Math.LN2;           // log of C(t,j)/2^t
const half = t / 2, Rm = 40, shell = new Float64Array(Rm + 1), cubeS = new Float64Array(Rm + 1);
for (let a = -Rm; a <= Rm; a++) for (let b = -Rm; b <= Rm; b++) for (let c = -Rm; c <= Rm; c++) {
  const w = Math.exp(lc(half + a) + lc(half + b) + lc(half + c)), r = Math.floor(Math.sqrt(a*a + b*b + c*c)), m = Math.max(Math.abs(a), Math.abs(b), Math.abs(c));
  if (r <= Rm) shell[r] += w; cubeS[m] += w; }
console.log('\nB. t = 256 flips a direction (sd 8). r, share of the units on the sphere shell [r, r+1), smooth form integrated over the shell, ratio');
const smooth = r => { let s = 0; for (let i = 0; i < 200; i++) { const x = r + (i + 0.5) / 200; s += 4 * Math.PI * x * x * Math.pow(2 / (Math.PI * t), 1.5) * Math.exp(-2 * x * x / t) / 200; } return s; };
for (const r of [2, 4, 8, 12, 16, 20, 24, 32]) console.log(String(r).padStart(4), shell[r].toExponential(6), smooth(r).toExponential(6), (shell[r] / smooth(r)).toFixed(5));
let tot = 0; for (let r = 0; r <= Rm; r++) tot += shell[r]; console.log('   shares over all shells to r = 40:', tot.toFixed(9));
