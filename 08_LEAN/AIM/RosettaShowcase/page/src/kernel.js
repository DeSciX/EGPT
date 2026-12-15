// "Check the proofs here": three buttons, each runs the independent checker on one export in a Web
// Worker (`kernel-worker.js`) and writes what it measured. The expected hashes and counts come from
// RECORD.json's `kernelCheck`, written into the figure by build.mjs; nothing here is typed.
const fig = typeof document !== 'undefined' ? document.getElementById('inst-kernel') : null;

const n = (v) => Number(v).toLocaleString('en-US');
const ms = (v) => `${n(Math.round(v))} ms`;
function el(tag, attrs = {}, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) if (k === 'class') e.className = v; else e.setAttribute(k, v);
  for (const kid of kids.flat(Infinity)) if (kid !== null && kid !== undefined) e.append(kid.nodeType ? kid : document.createTextNode(String(kid)));
  return e;
}

function show(out, run, expect, m, wallMs) {
  const isControl = run === 'control';
  const lines = [];
  if (m.error) {
    lines.push(el('p', { class: 'kc-verdict bad' }, `The check did not run: ${m.error}`));
  } else {
    const r = m.result ?? {};
    const shaLine = m.sha256 === null ? 'its sha256 was not computed (this browser has no crypto.subtle here)'
      : m.sha256 === expect.sha256 ? 'its sha256 is the one in the record' : `ITS SHA256 ${m.sha256} IS NOT THE ONE IN THE RECORD`;
    if (isControl) {
      lines.push(r.ok === false
        ? el('p', { class: 'kc-verdict refused-ok' }, 'Refused, as it must be. The checker stopped at ', el('code', {}, r.declaration ?? '(no declaration named)'),
          ` after ${n(r.checked_before_failure ?? 0)} declarations had checked.`)
        : el('p', { class: 'kc-verdict bad' }, 'THE FALSIFIED COPY WAS ACCEPTED.'));
      if (r.message) lines.push(el('p', { class: 'kc-line' }, 'The checker’s message: ', el('code', {}, r.message.replace(/\n/g, ' '))));
      lines.push(el('p', { class: 'kc-line' }, `The change made to the one-law export: ${expect.change}`));
    } else {
      lines.push(r.ok === true
        ? el('p', { class: 'kc-verdict good' }, `Accepted: ${n(r.checked)} declarations checked, none refused.`)
        : el('p', { class: 'kc-verdict bad' }, 'REFUSED: ', el('code', {}, r.declaration ?? ''), ` ${r.message ?? r.stage ?? ''}`));
      if (r.ok === true) lines.push(el('p', { class: 'kc-line' }, 'Axioms the proofs rest on: ', (r.axioms_admitted ?? []).map((a, i) => [i ? ', ' : '', el('code', {}, a)]), '.'));
    }
    lines.push(el('dl', { class: 'readout kc-readout' },
      el('div', {}, el('dt', {}, 'declarations checked'), el('dd', {}, n(r.ok ? r.checked : r.checked_before_failure ?? 0))),
      el('div', {}, el('dt', {}, 'bytes fetched'), el('dd', {}, n(m.wasmBytes + m.exportBytes))),
      el('div', {}, el('dt', {}, 'fetch'), el('dd', {}, ms(m.fetchMs))),
      el('div', {}, el('dt', {}, 'check'), el('dd', {}, ms(m.checkMs))),
      el('div', {}, el('dt', {}, 'from the press'), el('dd', {}, ms(wallMs)))));
    lines.push(el('p', { class: 'result' }, `measured in this page: the checker ${n(m.wasmBytes)} bytes and the export ${n(m.exportBytes)} bytes fetched in ${ms(m.fetchMs)}; `,
      `the checker started in ${ms(m.instantiateMs)}; the check took ${ms(m.checkMs)}; its memory at the end ${n(m.memoryBytes)} bytes. The export as fetched: ${shaLine}.`));
  }
  out.replaceChildren(el('h4', {}, expect.title), ...lines);
}

if (fig) {
  const data = JSON.parse(fig.dataset.kernel);
  const buttons = [...fig.querySelectorAll('button[data-run]')];
  const outs = Object.fromEntries([...fig.querySelectorAll('[data-kc-out]')].map((o) => [o.dataset.kcOut, o]));
  for (const b of buttons) {
    b.disabled = false;
    b.addEventListener('click', () => {
      const run = b.dataset.run, expect = data.runs[run], out = outs[run];
      buttons.forEach((x) => { x.disabled = true; });
      b.setAttribute('aria-pressed', 'true');
      out.replaceChildren(el('h4', {}, expect.title), el('p', { class: 'waiting' }, `Checking ${expect.file}…`));
      const t0 = performance.now();
      const worker = new Worker('kernel-worker.js', { type: 'module' });
      const finish = (m) => {
        worker.terminate();
        show(out, run, expect, m, performance.now() - t0);
        out.dataset.kcDone = '1';
        buttons.forEach((x) => { x.disabled = false; });
        b.setAttribute('aria-pressed', 'false');
      };
      worker.onmessage = ({ data: m }) => finish(m);
      worker.onerror = (e) => finish({ error: e.message || 'the worker failed to start' });
      worker.postMessage({ wasm: data.wasm, file: expect.file });
    });
  }
  fig.querySelector('[data-kc-wait]')?.remove();
}
