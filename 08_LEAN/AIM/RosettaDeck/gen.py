"""Build a standalone player from the authored project; never rewrite the slides."""
from pathlib import Path
import json
ROOT = Path(__file__).resolve().parent
project = ROOT / 'project'
def build():
    deck = json.loads((project / 'deck.json').read_text())
    ids = deck['order']
    if len(ids) != len(set(ids)):
        raise ValueError('Duplicate slide IDs')
    slides = '\n'.join((project / 'slides' / (key + '.html')).read_text() for key in ids)
    css = (project / 'deck.css').read_text()
    model = (project / 'station-model.js').read_text()
    interactions = (project / 'deck-interactions.js').read_text()
    frame = """body{margin:0;background:#1F1A14;color:#F4EEDD;font-family:Arial,sans-serif;overflow:hidden}
#stage{position:absolute;top:0;left:0;width:1920px;height:1080px;transform-origin:top left}
main>section{width:1920px;height:1080px;box-sizing:border-box;overflow:auto}
main>section[hidden]{display:none}aside{display:none}
nav{position:fixed;bottom:0;left:0;right:0;height:64px;display:flex;gap:20px;align-items:center;justify-content:center;background:#1F1A14;z-index:10}
nav button{font:18px Arial;padding:8px 20px;background:#F4EEDD;border:0;color:#1F1A14;border-radius:3px}nav button:disabled{opacity:.4}
button:focus-visible,input:focus-visible,select:focus-visible{outline:4px solid #B4551E;outline-offset:3px}
.show-notes section:not([hidden]) aside{display:block;position:fixed;bottom:0;left:0;right:0;padding:30px;background:#1F1A14;color:#fff;font:24px/1.4 Arial;z-index:5}
@media print{body{overflow:visible}#stage{position:static;transform:none!important}main>section,main>section[hidden]{display:block!important;break-after:page}nav{display:none}}
"""
    page = '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>The Champollion Method</title><style>'+css+frame+'</style></head><body><main id="stage">'+slides+'</main><nav aria-label="Slide navigation"><button id="previous" type="button">Previous</button><span id="position" aria-live="polite"></span><button id="next" type="button">Next</button><button id="notes" type="button" aria-pressed="false">Source notes</button></nav><script>'+model+'</script><script>'+interactions+'</script></body></html>'
    (ROOT / 'index.html').write_text(page)
    print('Built index.html from', len(ids), 'authored slides')
if __name__ == '__main__':
    build()
