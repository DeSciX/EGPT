// Glue for rosetta_check.wasm (wasm32-unknown-unknown, no imports). Works wherever WebAssembly
// does; it was run in Node only.
//   const c = await loadChecker(wasmBytes);  const r = c.check(exportBytes);
// r is the checker's JSON result. A failed check traps inside the module (the checker reports a
// failure by panicking); the result text is read from the module's memory after the trap, and
// the instance must not be used again.
export async function loadChecker(wasmBytes) {
  const { instance } = await WebAssembly.instantiate(wasmBytes, {});
  const x = instance.exports;
  const readResult = () => {
    const p = x.rc_result_ptr(), n = x.rc_result_len();
    if (!p || !n) return null;
    return JSON.parse(new TextDecoder().decode(new Uint8Array(x.memory.buffer, p, n)));
  };
  return {
    memoryBytes: () => x.memory.buffer.byteLength,
    check(exportBytes) {
      const p = x.rc_alloc(exportBytes.length);
      new Uint8Array(x.memory.buffer, p, exportBytes.length).set(exportBytes);
      try {
        x.rc_check(p, exportBytes.length);
      } catch (e) {
        const r = readResult();
        if (r && r.ok === false) return { ...r, trap: String(e) };
        return { ok: false, stage: 'trap', message: String(e) };
      }
      return readResult();
    },
  };
}
