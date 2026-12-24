# The DeSciX IP-IPO

A 23-slide deck dated November 2026: DeSciX and the IP-IPO, with EGPT as the prototype; contributing against investing; how the IP-IPO works (the tokens, the Nasdaq equivalence, the gates and the earned float); the launch; and an appendix comparing the DeSciX path with SpaceX, OpenAI and Anthropic.

| File | What it is |
|---|---|
| [deck/index.html](deck/index.html) | The deck as a standalone player: open it in a browser, use Previous and Next or the arrow keys. A slide has its own address, `deck/index.html#<slide id>`. It works without a server |
| [deck/project/](deck/project/) | The authored deck: `deck.json` (slide order and sections), `slides/*.html`, one file per slide, and `images/`. The slides carry their own inline styles; there is no `deck.css` |
| [deck/gen.py](deck/gen.py) | Builds `deck/index.html` from `deck/project/` |

## Rebuild the deck

    python3 gen.py

Run it from the `deck/` folder. It reads the slide order from `project/deck.json` and joins the slides named there into `index.html`; it never changes the slides.

## How it renders

Styles: the slides assume the authoring tool's reset of default margins on headings, paragraphs and lists, which the export did not carry. `gen.py` supplies that one reset (`margin:0`) in the player frame.

Fonts: the slides name IBM Plex Sans and Source Serif 4 and fall back to Arial and Georgia. The player loads no web fonts, so it shows the fallbacks.

Pictures: the one `img` element, on the "prototype" slide, shows the image held in `deck/project/images/`, named by its asset id in the authoring tool.

Speaker notes: the authored deck has a speaker note on each slide. This public copy omits them; the slides are otherwise as authored.
