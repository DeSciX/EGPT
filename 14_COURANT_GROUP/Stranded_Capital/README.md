# Stranded capital after the midterms

An analysis of who is exposed to stalled data-center construction after the 2026 midterms, who has
capacity, and what FatSwarm, as software on installed hardware, changes. The report is dated
16 December 2026; the deck is dated 17 December 2026. One figure is measured (Gnat, router v0, 2.5X
an Nvidia H200 and 103X an Intel server in AI output per megawatt); the scenario figures are modelled
and labelled as such in both.

| File | What it is |
|---|---|
| [report.md](report.md) | The report as text. Its five charts appear as "*Chart: …*" caption lines; the charts are in the PDF |
| [report.pdf](report.pdf) | The same report with its charts, 21 pages |
| [deck/index.html](deck/index.html) | The deck, 20 slides, as a standalone player: open it in a browser, use Previous and Next or the arrow keys. A slide has its own address, `deck/index.html#<slide id>`. It works without a server |
| [deck/project/](deck/project/) | The authored deck: `deck.json` (slide order), `deck.css`, and `slides/*.html`, one file per slide |
| [deck/gen.py](deck/gen.py) | Builds `deck/index.html` from `deck/project/` |

## Rebuild the deck

    python3 gen.py

Run it from the `deck/` folder. It reads the slide order from `project/deck.json`, joins the slides
named there with `project/deck.css` into `index.html`, and never changes the slides. To change a
slide, edit its file in `project/slides/` and run `gen.py` again.
