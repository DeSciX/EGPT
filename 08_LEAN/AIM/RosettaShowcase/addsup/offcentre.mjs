// Design aid, exact integers. NOT support for any claim. The paper's count off balance.
// W(N, M) = C(N + M - 1, M): M units in N boxes. Which exact lines carry it from the balanced case?
const choose = (n, k) => { if (k < 0n || k > n) return 0n; let r = 1n; for (let i = 1n; i <= k; i++) r = r * (n - k + i) / i; return r; };
const W = (N, M) => choose(N + M - 1n, M);
// A. one unit more: W(N, M+1) * (M+1) == W(N, M) * (N+M)          [the paper's exact rate: a unit named against a place]
// B. one box more:  W(N+1, M) * N == W(N, M) * (N+M)              [a bar named against a place]
let okA = true, okB = true, n = 0;
for (let N = 1n; N <= 60n; N++) for (let M = 0n; M <= 60n; M++) { n++;
  if (W(N, M + 1n) * (M + 1n) !== W(N, M) * (N + M)) okA = false;
  if (W(N + 1n, M) * N !== W(N, M) * (N + M)) okB = false; }
console.log(`A. one unit more, W(N,M+1)(M+1) == W(N,M)(N+M): ${n} cases, all exact: ${okA}`);
console.log(`B. one box more,  W(N+1,M) N    == W(N,M)(N+M): ${n} cases, all exact: ${okB}`);
// C. the kept form K(N, M) = (N+M)^(N+M) / (N^N M^M) is not a whole number in general; cross-multiplied it is
//    K * N^N * M^M == (N+M)^(N+M). One unit more, exactly:
//    K(N,M+1) * (M+1)^(M+1) * (N+M)^(N+M) == K(N,M) * M^M * (N+M+1)^(N+M+1)   [whole numbers on both sides after clearing]
// so the RATIO kept/exact moves, one unit more, by the factor
//    (N+M+1)^(N+M+1) * M^M * (M+1)  /  ((N+M)^(N+M) * (M+1)^(M+1) * (N+M))  =  [(1 + 1/(N+M))^(N+M) * (N+M+1)/(N+M)] / (1 + 1/M)^M
// i.e. two "e-like" powers (1 + 1/n)^n, one at n = N+M and one at n = M, and one place over a place.
console.log('\nC. the step of kept/exact for one unit more is e_(N+M) * (N+M+1)/(N+M) / e_M, with e_n = (1+1/n)^n, exactly (rationals compared as integers):');
let okC = true; for (let N = 1n; N <= 30n; N++) for (let M = 1n; M <= 30n; M++) {
  // K(N,M) / W(N,M) as a rational: num = (N+M)^(N+M), den = N^N M^M W(N,M)
  const num0 = (N+M) ** (N+M), den0 = N ** N * M ** M * W(N, M);
  const num1 = (N+M+1n) ** (N+M+1n), den1 = N ** N * (M+1n) ** (M+1n) * W(N, M+1n);
  // claimed factor: [(N+M+1)^(N+M) / (N+M)^(N+M)] * [(N+M+1)/(N+M)] * [M^M / (M+1)^M]
  const fnum = (N+M+1n) ** (N+M) * (N+M+1n) * M ** M, fden = (N+M) ** (N+M) * (N+M) * (M+1n) ** M;
  if (num1 * den0 * fden !== num0 * den1 * fnum) okC = false; }
console.log('   900 cases, all exact:', okC);
// D. so e enters as (1 + 1/n)^n at two levels, each exact; how far is it from e, and what is over?
console.log('\nD. n, e_n = (1+1/n)^n, (e - e_n) * 2n / e   [the part over is about e/(2n)]');
for (const n of [4, 16, 64, 256, 1024]) { const en = Math.pow(1 + 1 / n, n); console.log(String(n).padStart(6), en.toFixed(8), ((Math.E - en) * 2 * n / Math.E).toFixed(5)); }
// E. the count behind e_n: (n+1)^n against n^n is tables of n places over n+1 symbols against n symbols.
//    (n+1)^n = sum_k C(n,k) n^(n-k): the library's density law (the binomial as one Equiv) at d = n places, mode n + 1.
let okE = true; for (let m = 1n; m <= 40n; m++) { let s = 0n; for (let k = 0n; k <= m; k++) s += choose(m, k) * m ** (m - k); if (s !== (m + 1n) ** m) okE = false; }
console.log('\nE. (n+1)^n == sum_k C(n,k) n^(n-k), n = 1..40 (the density law\'s line at d = n, a symbol of n + 1 values):', okE);
