// The front of "The paper" view, for a new reader: built from the manifest's `front` object, whose
// words are set as they are. This file adds the typesetting of the mathematics (HTML and CSS only)
// and the labels; it writes no sentence of the argument.

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

// ---- mathematics from a plain-text spelling: fractions, superscripts, subscripts
const OPEN = '({', CLOSE = ')}';
/** the place of the bracket that closes the one at i */
function closing(s, i) {
  let d = 0;
  for (let k = i; k < s.length; k++) {
    if (OPEN.includes(s[k])) d++;
    else if (CLOSE.includes(s[k])) { d--; if (d === 0) return k; }
  }
  throw new Error(`a bracket is not closed in the formula: ${s}`);
}
/** the first " / " that is inside no bracket */
function spacedSlash(s) {
  let d = 0;
  for (let k = 0; k < s.length; k++) {
    if (OPEN.includes(s[k])) d++;
    else if (CLOSE.includes(s[k])) d--;
    else if (d === 0 && s.startsWith(' / ', k)) return k;
  }
  return -1;
}
const unwrap = (t) => { t = t.trim(); return t[0] === '(' && closing(t, 0) === t.length - 1 ? t.slice(1, -1).trim() : t; };

/** letters, figures and signs, with `x_B` as a subscript and `x^{…}` as a superscript */
function atoms(s, ctx) {
  let out = '';
  for (let k = 0; k < s.length;) {
    if (s.startsWith('^{', k)) {
      const c = closing(s, k + 1);
      out += `<sup>${atoms(s.slice(k + 2, c).replace(/\s*\/\s*/g, '/').replace(/ /g, ' '), { ...ctx, sup: true })}</sup>`;
      k = c + 1; continue;
    }
    const m = /^([A-Za-z]+)(?:_([A-Za-z0-9]))?/.exec(s.slice(k));
    if (m) {
      const upright = !ctx.italic || m[1] === 'ln';
      out += (upright ? esc(m[1]) : `<i>${esc(m[1])}</i>`) + (m[2] ? `<sub>${esc(m[2])}</sub>` : '');
      k += m[0].length; continue;
    }
    out += esc(s[k]); k++;
  }
  return out;
}
const frac = (num, den) => `<span class="frac"><span class="num">${num}</span><span class="den">${den}</span></span>`;

/** set a plain-text spelling: `a / b` becomes a fraction with a bar (the numerator runs back to the
 *  last `=`, `·`, `:` or `,`; the denominator is a bracketed group or runs on to the next of those) */
export function typeset(s, ctx = {}) {
  const i = spacedSlash(s);
  if (i >= 0) {
    let a = 0, d = 0;
    for (let k = i - 1; k >= 0; k--) {
      if (CLOSE.includes(s[k])) d++;
      else if (OPEN.includes(s[k])) d--;
      else if (d === 0 && '=·:,'.includes(s[k])) { a = k + 1; break; }
    }
    let j = i + 3, b;
    while (s[j] === ' ') j++;
    if (s[j] === '(') { b = closing(s, j) + 1; while (s[b] === '!') b++; } else {
      b = s.length; d = 0;
      for (let k = j; k < s.length; k++) {
        if (OPEN.includes(s[k])) d++;
        else if (CLOSE.includes(s[k])) d--;
        else if (d === 0 && '=·,;'.includes(s[k])) { b = k; break; }
      }
    }
    return `${typeset(s.slice(0, a), ctx)}${a > 0 ? ' ' : ''}${frac(typeset(unwrap(s.slice(a, i)), ctx), typeset(unwrap(s.slice(j, b)), ctx))}${typeset(s.slice(b), ctx)}`;
  }
  const t = /([A-Za-z0-9]+)\/([A-Za-z0-9]+)/.exec(s);
  if (t) return `${typeset(s.slice(0, t.index), ctx)}${frac(atoms(t[1], ctx), atoms(t[2], ctx))}${typeset(s.slice(t.index + t[0].length), ctx)}`;
  for (let k = 0; k < s.length; k++) {
    if (s[k] === '{') { k = closing(s, k); continue; }
    if (s[k] !== '(') continue;
    const c = closing(s, k);
    if (spacedSlash(s.slice(k + 1, c)) >= 0) return `${typeset(s.slice(0, k), ctx)}${typeset(s.slice(k + 1, c), ctx)}${typeset(s.slice(c + 1), ctx)}`;
    k = c;
  }
  return atoms(s, ctx);
}

// ---- the front
/** `head` sits under the title, above the counts and the tabs; `body` opens the paper view */
export function frontHtml({ front, byId, anchor, instrument }) {
  const p = (t) => `<p>${esc(t)}</p>`;
  const mark = (id) => {
    const s = byId[id];
    if (!s) throw new Error(`the manifest's front names ${id}, which is not a line of the checklist`);
    return `<a class="mark ${s.state}" href="#${anchor(id)}" title="${s.state.toLowerCase()}: ${esc(s.slot.title)}" aria-label="${s.state.toLowerCase()}: ${esc(s.slot.title)}"></a>`;
  };
  const built = (ids) => {
    const st = ids.map((id) => byId[id]?.state);
    const marks = `<span class="marks">${ids.map(mark).join('')}</span>`;
    if (st.every((x) => x === 'ACCEPTED')) return `accepted ${marks}`;
    return `${st.filter((x) => x === 'FILLED' || x === 'ACCEPTED').length} of ${ids.length} built ${marks}`;
  };
  const COLS = ['The known script: the textbook', 'The root: what is counted', 'The modern language: the station', 'Checked by computer?'];

  const head = `<p class="standfirst">${esc(front.question)}</p>
<figure class="formula"><figcaption>${esc(front.formula.label)}</figcaption>
<div class="mathbox"><span class="math display" role="math" aria-label="${esc(front.formula.html)}">${typeset(front.formula.html, { italic: true })}</span></div></figure>
${front.lede.map(p).join('\n')}`;

  const MT = front.method_table;
  const body = `<section id="method" class="front">
<h2>${esc(front.method_title)}</h2>
${front.method.map(p).join('\n')}
<div class="tablebox chainbox"><table class="chain method">
<thead><tr>${MT.cols.map((c) => `<th scope="col">${esc(c)}</th>`).join('')}</tr></thead>
<tbody>
${MT.rows.map((r) => `<tr class="method-row"><th scope="row" data-label="${esc(MT.cols[0])}">${esc(r[0])}</th>${r.slice(1).map((c, i) => `<td data-label="${esc(MT.cols[i + 1])}">${esc(c)}</td>`).join('')}</tr>`).join('\n')}
</tbody></table></div>
<h3>${esc(front.method_steps_title)}</h3>
<ol class="method-steps">
${front.method_steps.map((x) => `<li><strong>${esc(x.name)}</strong> ${esc(x.text)}</li>`).join('\n')}
</ol>
</section>
<section id="counted" class="front">
<h2>${esc(front.counted_title)}</h2>
${front.counted.map(p).join('\n')}
${instrument}
<p class="note">The computer-checked statements further down this page are written in a proof language called Lean, and Lean proves them. This page does not run Lean. The instrument above runs a JavaScript copy of the same definitions: it computes both sides at the numbers you pick, in exact whole numbers, and follows every unit of the budget out and back. That is an evaluation at those numbers; it is not a proof.</p>
</section>
<section id="chain" class="front">
<h2>${esc(front.chain_title)}</h2>
<p>${esc(front.chain_intro)}</p>
<div class="tablebox chainbox"><table class="chain">
<thead><tr>${COLS.map((c) => `<th scope="col">${c}</th>`).join('')}</tr></thead>
<tbody>
${front.chain.map((r) => `<tr class="chain-row"><td data-label="${COLS[0]}"><span class="math">${typeset(r.textbook)}</span></td><td data-label="${COLS[1]}">${esc(r.counted)}</td><td data-label="${COLS[2]}">${esc(r.station)}</td><td class="c-built" data-label="${COLS[3]}">${built(r.slots)}</td></tr>`).join('\n')}
</tbody></table></div>
<p class="keyline"><span class="sw ACCEPTED"></span>accepted &nbsp; <span class="sw FILLED"></span>built &nbsp; <span class="sw OPEN"></span>still to be built. A mark links to its line of the checklist.</p>
</section>
<section id="nature" class="front">
<h2>${esc(front.nature_title)}</h2>
${front.nature.map(p).join('\n')}
</section>
<section id="names" class="front">
<h2>${esc(front.names_title)}</h2>
<p>${esc(front.names_intro)}</p>
${front.names.map((n) => `<figure class="quote"><blockquote><p>“${esc(n.quote).replace(/ \/ /g, '<br>')}”</p></blockquote><figcaption>${esc(n.who)}. ${esc(n.source)}</figcaption></figure>
<p class="gloss">${esc(n.gloss)}</p>`).join('\n')}
${front.names_more.map((m) => `<h3>${esc(m.title)}</h3>
<p>${esc(m.text)}${m.slots ? ` <span class="onlist">On the checklist: <span class="marks">${m.slots.map(mark).join('')}</span></span>` : ''}</p>`).join('\n')}
</section>
<section id="books" class="front">
<h2>${esc(front.landauer_title)}</h2>
${front.landauer.map(p).join('\n')}
</section>`;

  return { head, body };
}

/** the Background view: the manifest's `background`, its words only; a link only where the item
 *  carries a `url` */
export function backgroundHtml(bg) {
  let items = 0, links = 0;
  const item = (it) => {
    items++;
    let link = '';
    if (it.url !== undefined) {
      if (!/^https:\/\/[^\s"<>]+$/.test(it.url) || !it.urlLabel) throw new Error(`a background item's url or its label is not usable: ${it.cite}`);
      links++;
      link = `<p class="bg-link"><a href="${esc(it.url)}" target="_blank" rel="noopener">${esc(it.urlLabel)}</a></p>`;
    }
    return `<li class="bg-item"><p class="bg-cite">${esc(it.cite)}</p><p class="bg-note">${esc(it.note)}</p>${link}</li>`;
  };
  const html = `<h2 class="plainhead">${esc(bg.title)}</h2>
<p>${esc(bg.intro)}</p>
${bg.groups.map((g) => `<h3>${esc(g.title)}</h3>\n<ul class="bg">${g.items.map(item).join('\n')}</ul>`).join('\n')}`;
  return { html, items, links };
}
