// Loads the published @descix/egpt-math-sdk (pinned) for the page.
// The SDK's module and WASM glue are imported from the package's CDN copy. The WASM binary is
// taken from the same CDN copy; a host that does not let a page fetch from the CDN serves the
// same file beside the page instead (same name), and the loader reports which one it used.
// A failure of both is thrown, naming both URLs: the page then shows no arithmetic at all.
export const EGPT_MATH_SDK_VERSION = '0.3.4-p2.1';
const CDN = 'https://cdn.jsdelivr.net/npm/@descix/egpt-math-sdk@' + EGPT_MATH_SDK_VERSION + '/dist';
const WASM = 'egpt_math_sdk_wasm_bg.wasm';

export async function loadEgptMath() {
  const { createEgptMathSdk } = await import(CDN + '/index.js');
  const wasmModuleUrl = CDN + '/wasm/egpt_math_sdk_wasm.js';
  const sources = [['cdn', CDN + '/wasm/' + WASM], ['beside the page', new URL('./' + WASM, import.meta.url).toString()]];
  const errors = [];
  for (const [source, wasmUrl] of sources) {
    try {
      const sdk = await createEgptMathSdk({ wasmUrl, wasmModuleUrl });
      return { sdk, version: EGPT_MATH_SDK_VERSION, backend: sdk.activeMathBackend, wasmSource: source };
    } catch (e) { errors.push(source + ' (' + wasmUrl + '): ' + (e && e.message ? e.message : e)); }
  }
  throw new Error('@descix/egpt-math-sdk ' + EGPT_MATH_SDK_VERSION + ' did not load its WASM. ' + errors.join(' | '));
}
