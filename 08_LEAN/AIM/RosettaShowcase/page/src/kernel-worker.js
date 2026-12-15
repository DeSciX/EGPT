// The kernel check's Web Worker: one run, then the page ends the worker (a refused check traps the
// checker's instance, which is not used again). It fetches the checker and one export by relative
// URL, hashes the export as fetched, and runs the checker's glue on it.
import { loadChecker } from './kernel/rosetta_check.mjs';

const hex = (buf) => [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');

self.onmessage = async ({ data: { wasm, file } }) => {
  try {
    const t0 = performance.now();
    const [w, x] = await Promise.all([wasm, file].map(async (u) => {
      const r = await fetch(u);
      if (!r.ok) throw new Error(`fetching ${u}: HTTP ${r.status}`);
      return new Uint8Array(await r.arrayBuffer());
    }));
    const t1 = performance.now();
    const sha256 = self.crypto?.subtle ? hex(await self.crypto.subtle.digest('SHA-256', x)) : null;
    const t2 = performance.now();
    const checker = await loadChecker(w);
    const t3 = performance.now();
    const result = checker.check(x);
    const t4 = performance.now();
    self.postMessage({
      done: true, result, sha256, wasmBytes: w.length, exportBytes: x.length,
      fetchMs: t1 - t0, hashMs: t2 - t1, instantiateMs: t3 - t2, checkMs: t4 - t3, memoryBytes: checker.memoryBytes(),
    });
  } catch (e) {
    self.postMessage({ done: true, error: String(e?.message ?? e) });
  }
};
