# FRQTL and the Data Center Opportunity

A 14-slide deck dated 12 November 2026, for the data-center audience: the market, the problem, what FRQTL does to a data center, a market and a phone fleet, and why its figures are hypotheses.

| File | What it is |
|---|---|
| [deck/index.html](deck/index.html) | The deck as a standalone player: open it in a browser, use Previous and Next or the arrow keys. A slide has its own address, `deck/index.html#<slide id>`. It works without a server |
| [deck/project/](deck/project/) | The authored deck: `deck.json` (slide order), `slides/*.html`, one file per slide, and `images/`. The slides carry their own inline styles; there is no `deck.css` |
| [deck/gen.py](deck/gen.py) | Builds `deck/index.html` from `deck/project/` |

## Rebuild the deck

    python3 gen.py

Run it from the `deck/` folder. It reads the slide order from `project/deck.json` and joins the slides named there into `index.html`; it never changes the slides.

## How it renders

Styles: the slides assume the authoring tool's reset of default margins on headings, paragraphs and lists, which the export did not carry. `gen.py` supplies that one reset (`margin:0`) in the player frame; without it, 13 of the 14 slides overflow their 1920 by 1080 page. With it, 13 fit; the "hypotheses" slide runs about 80 pixels over with the fallback fonts and scrolls inside its page.

Fonts: the slides name IBM Plex Sans and Source Serif 4 and fall back to Arial and Georgia. The player loads no web fonts, so it shows the fallbacks.

Pictures: five `img` elements (the cover and the four on the mirror slide) show four images held in `deck/project/images/`, named by their asset ids in the authoring tool; the cover image is used twice.

Speaker notes: each slide ends with an `<aside>` of notes. They remain in the slide files and the player does not display them.
