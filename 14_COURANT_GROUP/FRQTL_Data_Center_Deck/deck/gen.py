"""Build a standalone player from the authored project; never rewrite the slides."""
from pathlib import Path
import json
ROOT = Path(__file__).resolve().parent
project = ROOT / 'project'
PLAYER = """(function(){
 'use strict';
 const byId=id=>document.getElementById(id);
 const sections=[...document.querySelectorAll('main > section')];
 let current=0;
 function resize(){
  const scale=Math.min(innerWidth/1920,(innerHeight-64)/1080);
  byId('stage').style.transform='scale('+Math.max(.1,scale)+')';
 }
 function go(index){
  current=Math.max(0,Math.min(sections.length-1,index));
  sections.forEach((s,i)=>{s.hidden=i!==current;s.setAttribute('aria-hidden',String(i!==current));});
  byId('position').textContent=(current+1)+' / '+sections.length;
  byId('previous').disabled=current===0;byId('next').disabled=current===sections.length-1;
  history.replaceState(null,'','#'+sections[current].id);resize();
 }
 const at=()=>Math.max(0,sections.findIndex(s=>s.id===location.hash.slice(1)));
 byId('previous').onclick=()=>go(current-1);byId('next').onclick=()=>go(current+1);
 addEventListener('keydown',e=>{
  if(/INPUT|SELECT|TEXTAREA|BUTTON/.test(e.target.tagName)) return;
  if(e.key==='ArrowRight'||e.key==='PageDown'||e.key===' '){e.preventDefault();go(current+1);}
  if(e.key==='ArrowLeft'||e.key==='PageUp'){e.preventDefault();go(current-1);}
 });
 addEventListener('resize',resize);
 addEventListener('hashchange',()=>go(at()));
 go(at());
})();
"""
def build():
    deck = json.loads((project / 'deck.json').read_text())
    ids = deck['order']
    if len(ids) != len(set(ids)):
        raise ValueError('Duplicate slide IDs')
    slides = '\n'.join((project / 'slides' / (key + '.html')).read_text() for key in ids)
    css_file = project / 'deck.css'
    css = css_file.read_text() if css_file.exists() else ''  # this deck's slides carry inline styles and no deck.css
    frame = """h1,h2,h3,h4,p,ul,ol,figure{margin:0}
body{margin:0;background:#14213D;color:#EEF2F7;font-family:Arial,sans-serif;overflow:hidden}
#stage{position:absolute;top:0;left:0;width:1920px;height:1080px;transform-origin:top left}
main>section{width:1920px;height:1080px;box-sizing:border-box;overflow:auto}
main>section[hidden]{display:none}
aside{display:none}
nav{position:fixed;bottom:0;left:0;right:0;height:64px;display:flex;gap:20px;align-items:center;justify-content:center;background:#14213D;z-index:10}
nav span{color:#EEF2F7;font:18px Arial}
nav button{font:18px Arial;padding:8px 20px;background:#EEF2F7;border:0;color:#14213D;border-radius:3px}nav button:disabled{opacity:.4}
button:focus-visible{outline:4px solid #C27A12;outline-offset:3px}
@media print{body{overflow:visible}#stage{position:static;transform:none!important}main>section,main>section[hidden]{display:block!important;break-after:page}nav{display:none}}
"""
    title = deck.get('title', 'FRQTL and the Data Center Opportunity')
    page = ('<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>'
            + title + '</title><style>' + css + frame + '</style></head><body><main id="stage">' + slides
            + '</main><nav aria-label="Slide navigation"><button id="previous" type="button">Previous</button><span id="position" aria-live="polite"></span><button id="next" type="button">Next</button></nav><script>'
            + PLAYER + '</script></body></html>')
    (ROOT / 'index.html').write_text(page)
    print('Built index.html from', len(ids), 'authored slides')
if __name__ == '__main__':
    build()
