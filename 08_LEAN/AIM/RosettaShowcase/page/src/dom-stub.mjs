// A minimal stand-in for the DOM, so `app.js` can run in Node and its text be read. It is not a
// browser: it holds only what `app.js` calls. `standIn(ids)` makes one figure per id, each with a
// controls box and an output box, as the built page has them.
class El {
  constructor(tag) { this.tagName = tag; this.nodeType = tag === '#text' ? 3 : 1; this.children = []; this.attrs = {}; this.dataset = {}; this.className = ''; this.own = ''; this.listeners = {}; }
  setAttribute(k, v) { this.attrs[k] = String(v); if (k.startsWith('data-')) this.dataset[k.slice(5)] = String(v); }
  getAttribute(k) { return this.attrs[k]; }
  append(...kids) { this.children.push(...kids); }
  replaceChildren(...kids) { this.children = [...kids]; }
  addEventListener(type, fn) { this.listeners[type] = fn; }
  set textContent(t) { this.own = String(t); this.children = []; }
  get textContent() { return this.own + this.children.map((c) => c.textContent).join(''); }
  set value(v) { this.attrs.value = v; }
  get value() { return this.attrs.value; }
  * walk() { for (const c of this.children) if (c.nodeType === 1) { yield c; yield* c.walk(); } }
  matches(sel) { const m = /^([a-z]*)(?:\[([a-z-]+)\])?$/.exec(sel); if (!m) throw new Error(`the stand-in DOM does not read the selector ${sel}`); return (!m[1] || this.tagName === m[1]) && (!m[2] || m[2] in this.attrs); }
  querySelectorAll(sel) { return [...this.walk()].filter((n) => n.matches(sel)); }
  querySelector(sel) { return this.querySelectorAll(sel)[0] ?? null; }
}

export function standIn(ids) {
  const root = new El('root'), figs = {};
  for (const id of ids) {
    const f = new El('figure'), c = new El('div'), o = new El('div');
    c.setAttribute('data-controls', 'N p cost'); o.setAttribute('data-out', '');
    f.append(c, o); root.append(f); figs[id] = f;
  }
  const document = {
    createElement: (t) => new El(t),
    createTextNode: (t) => { const n = new El('#text'); n.own = String(t); return n; },
    getElementById: (id) => figs[id] ?? null,
    querySelector: (s) => root.querySelector(s),
    querySelectorAll: (s) => root.querySelectorAll(s),
  };
  /** the text an instrument wrote, a space between its blocks; `plain` leaves out what sits in a
   *  `details` block ("For programmers") or in code font */
  const plainOf = (n) => (n.nodeType === 1 && (n.tagName === 'details' || n.tagName === 'code') ? '' : n.own + n.children.map(plainOf).join(''));
  const text = (id, plain = false) => figs[id].querySelector('[data-out]').children.map((c) => (plain ? plainOf(c) : c.textContent)).join(' ');
  return { document, figs, text };
}
