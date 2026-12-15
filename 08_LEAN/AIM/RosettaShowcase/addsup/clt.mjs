// Design aid, exact integers. NOT support for any claim. The central limit theorem as a transport over the fold.
const choose = (n, k) => { if (k < 0n || k > n) return 0n; let r = 1n; for (let i = 1n; i <= k; i++) r = r * (n - k + i) / i; return r; };
// A. THE FOLD. C budgets of t flips joined: the tables of C records, parted by TOTAL weight, against the board of C*t flips.
const conv = (a, b) => { const r = new Array(a.length + b.length - 1).fill(0n); a.forEach((x, i) => b.forEach((y, j) => r[i + j] += x * y)); return r; };
let okA = true, nA = 0;
for (let t = 1n; t <= 8n; t++) { const board = []; for (let k = 0n; k <= t; k++) board.push(choose(t, k)); let acc = board;
  for (let C = 2n; C <= 6n; C++) { acc = conv(acc, board); nA++; acc.forEach((x, s) => { if (x !== choose(C * t, BigInt(s))) okA = false; }); } }
console.log(`A. the fold: C records of t flips by total weight == the board of C*t flips (C = 2..6, t = 1..8): ${nA} folds, all exact: ${okA}`);
// B. THE SHAPE is the same line at every budget: box(k+1) * (k+1) == box(k) * (n - k). So the fold carries the shape to itself.
let okB = true; for (let n = 1n; n <= 120n; n++) for (let k = 0n; k < n; k++) if (choose(n, k + 1n) * (k + 1n) !== choose(n, k) * (n - k)) okB = false;
console.log('B. the shape, one line at every budget: box(k+1)(k+1) == box(k)(n-k), n = 1..120:', okB);
// C. THE NORMALISER at the folded budget n = C*t (even): 2 * (2^n)^2 == pi_(n/2) * (central box)^2 * (n + 1)
let okC = true; const piHalf = [];
for (const [C, t] of [[3n, 2n], [3n, 16n], [3n, 64n], [3n, 256n], [5n, 64n], [6n, 128n]]) { const n = C * t, c = choose(n, n / 2n);
  piHalf.push([C, t, Number(2n * 4n ** n * 10n ** 12n / (c * c * (n + 1n))) / 1e12]); }
console.log('C. the normaliser after the fold, pi_(Ct/2) = 2 * 4^(Ct) / (central^2 (Ct + 1)):'); piHalf.forEach(([C, t, v]) => console.log('   C =', C.toString(), ' t =', String(t).padStart(4), ' ', v.toFixed(8)));
// D. THREE AXES. One step of the walk is one flip on each axis; after t steps the count at offsets (a, b, c) from the
//    centre is the product of three boxes. Exactly: count(a,b,c) * prod(rates) == central^3 (the shape line three times).
//    Two offsets of one squared distance (36): (6, 0, 0) and (4, 4, 2). Their exact counts' ratio, and its part over.
console.log('\nD. three axes, t flips an axis: count at (6,0,0) / count at (4,4,2)  [both at squared distance 36], and (ratio - 1) * t');
for (const t of [32n, 128n, 512n, 2048n, 8192n]) { const h = t / 2n, f = d => choose(t, h + d);
  const num = f(6n) * f(0n) * f(0n), den = f(4n) * f(4n) * f(2n); const r = Number(num * 10n ** 12n / den) / 1e12;
  console.log('   t =', String(t).padStart(5), ' ', r.toFixed(8), ' ', ((r - 1) * Number(t)).toFixed(3)); }
// E. A MODE OF p VALUES (not a flip): n symbols joined, parted by total. The fold is exact here too; the normaliser:
//    (p^n)^2 against 2 pi n (p^2 - 1)/12 * (central count)^2.
console.log('\nE. a mode of p values, n symbols joined: fold exact, and (p^n / central)^2 / (2 n (p^2-1)/12)  [-> pi if the same normaliser]');
for (const p of [3, 5]) { const base = new Array(p).fill(1n); let acc = base, okE = true;
  for (let n = 2; n <= 256; n++) { acc = conv(acc, base);
    if (n === 4) { const twice = conv(conv(base, base), conv(base, base)); if (!twice.every((x, i) => x === acc[i])) okE = false; }
    if ([16, 64, 256].includes(n)) { const c = acc[(acc.length - 1) / 2], tot = BigInt(p) ** BigInt(n);
      const v = Number(tot * tot * 10n ** 9n / (c * c)) / 1e9 / (2 * n * (p * p - 1) / 12); console.log('   p =', p, ' n =', String(n).padStart(3), ' ', v.toFixed(6), ' fold exact:', okE); } } }
