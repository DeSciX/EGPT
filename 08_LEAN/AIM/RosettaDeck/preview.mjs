import fs from 'node:fs'; import { createRequire } from 'node:module';
const require = createRequire(process.env.PLAYWRIGHT_FROM || (process.cwd() + '/package.json')); const { chromium } = require('playwright');
const R = process.argv[2]; const deck = JSON.parse(fs.readFileSync(R + '/project/deck.json', 'utf8'));
const css = fs.readFileSync(R + '/project/deck.css', 'utf8');
const html = `<!doctype html><meta charset="utf-8"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=EB+Garamond:wght@400..700&family=Public+Sans:wght@400;600&display=swap"><style>body{margin:0} section{width:1920px;min-height:1080px;box-sizing:border-box;overflow:visible;display:block} aside{display:none} ${css}</style>` + deck.order.map((id) => fs.readFileSync(`${R}/project/slides/${id}.html`, 'utf8')).join('\n');
fs.writeFileSync(R + '/preview.html', html);
const b = await chromium.launch({ headless: true });
try { const p = await b.newPage({ viewport: { width: 1920, height: 1080 } }); await p.goto('file://' + R + '/preview.html'); await p.waitForTimeout(1500);
  const r = await p.evaluate(() => [...document.querySelectorAll('section')].map((s) => { const kids = [...s.children].filter((c) => c.tagName !== 'ASIDE'); const bottom = Math.max(...kids.map((c) => c.getBoundingClientRect().bottom)) - s.getBoundingClientRect().top; const right = Math.max(...[...s.querySelectorAll('*')].map((c) => c.getBoundingClientRect().right)); return `${s.id} bottom ${Math.round(bottom)} right ${Math.round(right)}`; }));
  console.log(r.join('\n'));
  for (const id of process.argv.slice(3)) { await (await p.$('#' + id)).screenshot({ path: `${R}/${id}.png` }); }
} finally { await b.close(); }
