// node run_node.mjs <rosetta_check.wasm> <export.ndjson>
// One fresh instance, one export. Prints one JSON line with the result, times and memory.
import { readFileSync } from 'node:fs';
import { performance } from 'node:perf_hooks';
import { loadChecker } from '../../page/kernel/rosetta_check.mjs';
const [wasmPath, exportPath] = process.argv.slice(2);
const t0 = performance.now();
const wasmBytes = readFileSync(wasmPath);
const exportBytes = readFileSync(exportPath);
const t1 = performance.now();
const c = await loadChecker(wasmBytes);
const t2 = performance.now();
const result = c.check(exportBytes);
const t3 = performance.now();
console.log(JSON.stringify({
  wasm: wasmPath.split('/').pop(), export: exportPath.split('/').pop(),
  wasmBytes: wasmBytes.length, exportBytes: exportBytes.length,
  readFilesMs: +(t1 - t0).toFixed(1), instantiateMs: +(t2 - t1).toFixed(1), checkMs: +(t3 - t2).toFixed(1),
  wasmMemoryBytes: c.memoryBytes(), nodeRssBytes: process.memoryUsage().rss, node: process.version, result,
}));
process.exit(result && result.ok ? 0 : 1);
