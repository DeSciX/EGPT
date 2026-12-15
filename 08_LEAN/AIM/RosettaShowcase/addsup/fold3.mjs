// Design aid, supports no claim. The paper's count W(N, M) = C(N + M - 1, M) is a box of the board
// of n = N + M - 1 flips (M heads). Three budgets of t flips joined (the source's centralLimit at
// C = 3): the paper's count at the folded budget against the three directions' counts joined.
const ch = (n, k) => { if (k < 0 || k > n) return 0n; let r = 1n; for (let i = 1n; i <= BigInt(k); i++) r = r * (BigInt(n) - i + 1n) / i; return r; };
const W = (N, M) => ch(N + M - 1, M);
let cases = 0, bad = 0;
for (let t = 1; t <= 24; t++) for (let M = 0; M <= 3 * t; M++) {
  let sum = 0n;
  for (let a = 0; a <= Math.min(t, M); a++) for (let b = 0; b <= Math.min(t, M - a); b++) {
    const c = M - a - b; if (c > t) continue;
    sum += W(t - a + 1, a) * W(t - b + 1, b) * W(t - c + 1, c);   // each direction: N_i + M_i - 1 = t
  }
  cases++; if (sum !== W(3 * t - M + 1, M)) bad++;
}
console.log(`(A) three directions' paper counts joined by total M = the paper count at the folded budget 3t: ${cases} cases, ${bad} unequal`);
// (B) the same for any class count C, as one product of generating rows (no step from C to C + 1 is used: each C is computed whole)
let cb = 0, bb = 0;
for (const C of [2, 3, 4, 5, 6]) for (const t of [1, 2, 3, 5, 8]) {
  let row = [1n];
  for (let i = 0; i < C; i++) { const nx = Array(row.length + t).fill(0n); row.forEach((v, j) => { for (let a = 0; a <= t; a++) nx[j + a] += v * ch(t, a); }); row = nx; }
  row.forEach((v, M) => { cb++; if (v !== ch(C * t, M)) bb++; });
}
console.log(`(B) C directions, C in 2..6: ${cb} cases, ${bb} unequal`);
// (C) the units: the folded budget's units are the directions' units multiplied (2^(C t) = (2^t)^C), so every cost adds
console.log(`(C) 2^(3t) = (2^t)^3 for t = 1..64: ${Array.from({ length: 64 }, (_, i) => 2n ** BigInt(3 * (i + 1)) === (2n ** BigInt(i + 1)) ** 3n).every(Boolean)}`);
// (D) the stream's scale: the .real kind at t folds is the .nat kind at 2^t folds; the fold at that scale is C * 2^t flips
for (const t of [1, 2, 3, 4]) console.log(`(D) t = ${t}: stream scale 2^t = ${2 ** t} folds; three joined = ${3 * 2 ** t} flips; boxes of the folded board = ${3 * 2 ** t + 1}`);
