# Stranded capital after the midterms: who is exposed, and what FatSwarm changes

Dec 16, 2026 · @Essam

## Bottom line

The midterms turned AI capacity from a capital problem into a permission problem, and that changes who wins. New data centers now face moratoriums, repealed tax breaks and voter-approved bans, while existing, already-powered capacity is largely exempt. Capital committed on the assumption of steady new build (GPU orders for 2027–2028, debt-funded construction, contracted power not yet energized) is the most exposed.

The last week added a second shock on top of the first. Nvidia’s delayed quarterly report (Dec 9) showed up to $118 billion of guarantees behind its customers’ data centers, alongside federal probes tied to China chip diversion. The money that finances new build now runs partly through the chip supplier’s own balance sheet, and credit markets are charging more for debt tied to campuses not yet built.

FatSwarm speaks directly to that shift. It adds AI output to megawatts that are already permitted and running, on hardware that is already installed, and it is not tied to one chip vendor. The pitch to each player is no longer “build less”; it is “get output from capacity no one can take away from you”.

- **Most exposed:** Oracle and the debt-funded neoclouds (CoreWeave, Nebius). Large backlogs, heavy debt, and much of their contracted power not yet live.
- **Exposed but cushioned:** AWS, Microsoft, Google, Meta. Very large GPU commitments and 2027 build plans, but cash flow and the option to sweat existing fleets.
- **Exposed through demand:** Nvidia. Every delayed permit is a delayed order.
- **Helped:** owners of powered, permitted capacity today, including colocation sites and idle CPU fleets. FatSwarm makes that capacity worth more.

Measured against targeted, as the FatSwarm brief requires: Gnat (router v0) measured 2.5X an Nvidia H200 and 103X an Intel server in AI output per megawatt on Nov 19, 2026. Mosquito (20X+) and Honey Bee (30X+) are targets, not results.

## What changed after the midterms

On Nov 3, 2026 Democrats won both chambers of Congress and several data-center states, and voters approved nearly every local measure restricting data centers. The rules that follow mostly target *new* facilities; existing ones keep running.

| Date | Change | Why it matters for capital |
| --- | --- | --- |
| Dec 9, 2026 | Sen. Josh Hawley (R-Mo.) introduces the Moratorium on AI Data Centers Act: a one-year pause on construction and upgrades of AI data centers drawing 20 MW or more ([ppc.land](https://ppc.land/hawley-bill-would-halt-ai-data-center-construction-for-a-year/)) | Bipartisan signal. A national moratorium still faces a presidential veto ([KATU / TNND](https://katu.com/news/nation-world/ai-industry-faces-new-political-reality-after-democratic-gains-in-midterms-data-centers-moratorium-regulations)) |
| Dec 3, 2026 | Six state partial moratoriums in force; Ohio, Arizona, Massachusetts and Illinois paused data-center tax incentives; New York and Oregon paused some permitting ([Ballotpedia](https://news.ballotpedia.org/2026/12/03/five-states-have-active-moratoriums-on-data-center-permitting-or-tax-incentives/)) | Raises the cost and delay of new sites, not existing ones |
| Nov 4–7, 2026 | Texas elects Gina Hinojosa governor on a pledge to pause and ban new data centers ([ABC13](https://abc13.com/post/governor-elect-gina-hinojosa-vows-ban-future-data-centers-texas/20021143/)); Georgia’s governor-elect plans an executive order pausing new construction ([NeoTeo](https://www.neoteo.com/en/meta-president-says-data-center-building-may-get-harder-after-2026-midterms)) | Texas and Georgia hold about a third of US AI data-center investment ([StreetInsider](https://www.streetinsider.com/dr/news.php?id=27284768)) |
| Nov 3, 2026 | Ballot measures restricting data centers pass in 44 of 45 counted elections ([TNND](https://thenationaldesk.com/news/connect-to-congress/ai-industry-faces-new-political-reality-after-democratic-gains-in-midterms-data-centers-moratorium-regulations)); 32 of 34 winning governors back stronger regulation, 12 back bans or moratoriums ([NBC](https://www.nbcnewyork.com/news/national-international/ai-data-centers-midterm-elections/6568865/)) | Local permitting risk becomes the default |
| Aug–Nov 2026 | Texas: ERCOT audit of every data center in its queue (over 474 GW requested) before any can connect ([Office of the Governor](https://gov.texas.gov/news/post/governor-abbott-directs-comprehensive-data-center-audit)); the new governor may inherit ERCOT’s pause on energizing new large loads ([Ashurst Perkins Coie](https://www.ashurstperkinscoie.com/en/insights/2026-texas-midterm-results-key-takeaways-for-data-centers/)) | Power, not chips, sets the pace in Texas |
| Jun 18, 2026 | FERC orders all six grid operators to justify or reform how large loads connect ([Willkie](https://www.willkie.com/publications/2026/06/ferc-directs-grid-operators-to-reform-procedures-for-large-loads-connecting-to-the-bulk-transmission)) | Federal push to speed interconnection, with costs on the large load |

The common thread: data centers increasingly pay for their own grid upgrades and need local consent. That raises the price of the next megawatt, and raises the value of a megawatt already energized.

Markets priced this immediately. The S&P 500 fell 4.4% on Nov 5, its worst day since April 2025 ([Political.org](https://political.org/2026/11/05/ai-stock-wipeout-sends-sp-500-down-4-4-in-worst-day-since-april-2025-erasing-post-midterm-rally/)), and Nvidia lost about $450 billion in market value in one session ([24/7 Wall St.](https://247wallst.com/investing/2026/11/06/nvidia-just-had-its-worst-day-since-deepseek-losing-about-450-billion/)).

## Capital already committed, by player

The big four hyperscalers alone planned about $725 billion of 2026 capex, up 77% on 2025 ([Tom’s Hardware](https://www.tomshardware.com/tech-industry/big-tech/big-techs-ai-spending-plans-reach-725-billion)), and Moody’s puts hyperscaler capex near $1 trillion in 2027 ([DCD](https://datacenterdynamics.com/en/news/moodys-hyperscaler-capex-forecasts-marked-up-by-85bn-to-close-in-on-1trn-by-2027/)). The table shows what each player has locked in, and how it is funded.

| Player | What is committed | How it is funded | Exposure to the new rules |
| --- | --- | --- | --- |
| [AWS / Amazon](https://techcrunch.com/2026/08/26/amazon-just-tripled-its-order-of-nvidia-chips-over-surging-demand/) | About $220 billion cash capex in 2026; more than 3 million Nvidia GPUs committed for delivery through 2028, 2 million of them in 2027–2028 | Operating cash flow | GPUs arriving in 2027–2028 need powered sites that may now be delayed. Own chips (Trainium) give a second path |
| [Microsoft](https://www.tomshardware.com/tech-industry/big-tech/big-techs-ai-spending-plans-reach-725-billion) | About $190 billion capex in calendar 2026, $25 billion of it from higher memory prices | Operating cash flow | Has paused or slowed projects before (Ohio, Wisconsin), so it can flex |
| [Alphabet](https://finance.yahoo.com/markets/article/magnificent-7-earnings-rush-reveals-ai-spending-surge-with-hyperscaler-capex-set-to-reach-725-billion-in-2026-224901707.html) | $180–190 billion capex in 2026, rising “significantly” in 2027 | Operating cash flow | Large 2027 plan meets the new permitting climate |
| [Meta](https://finance.yahoo.com/markets/article/magnificent-7-earnings-rush-reveals-ai-spending-surge-with-hyperscaler-capex-set-to-reach-725-billion-in-2026-224901707.html) | $125–145 billion capex in 2026; a 1 GW El Paso venture with BlackRock ([ppc.land](https://ppc.land/hawley-bill-would-halt-ai-data-center-construction-for-a-year/)) | Cash flow plus joint-venture and lease finance | Gigawatt campuses are exactly what the 20 MW thresholds catch |
| [Oracle](https://theregister.com/paas-and-iaas/2026/06/11/oracles-ai-datacenter-splurge-gives-investors-the-capex-jitters/5254035) | $55.7 billion capex in fiscal 2026 (to May 2026), up from $21.2 billion; about $40 billion more to raise in fiscal 2027; debt near $135 billion ([Briefs](https://www.briefs.co/news/oracle-flags-cash-strain-as-ai-buildout-swells-debt-to-135-b/)) | Debt and new equity; customer prepayments | Builds before it earns. A permit delay moves cost forward and revenue back |
| [CoreWeave](https://fourweekmba.com/coreweave-stock/) | $132.5 billion backlog; 4.6 GW contracted power, about 1.7 GW active; 2026 capex $37–39 billion | About $46.9 billion of debt against a market value near $24.6 billion at end of November ([TECHi](https://www.techi.com/coreweave-market-value-half-debt-backlog-november-shares/)) | Roughly 2.9 GW of contracted power is not yet live and must clear the new rules |
| [Nvidia](https://247wallst.com/investing/2026/11/06/nvidia-just-had-its-worst-day-since-deepseek-losing-about-450-billion/) | Revenue tied to all of the above | Customers’ capex | “Nvidia gets paid when data centers get built”; UBS sees delays hitting much of the capacity planned for 2028 ([CoinCentral](https://coincentral.com/nvidia-nvda-stock-falls-9-as-washington-data-center-fears-hit-chip-sector/)) |

Two accounting facts sharpen the exposure. Hyperscalers depreciate servers over five to six years ([Fortune](https://fortune.com/2026/04/15/data-centers-hyperscalers-spending-billions-on-hardware-thats-worthless-in-3-years/)), while critics argue the economic life of AI hardware is two to three years. A GPU that waits a year for power loses a large share of its earning life before it earns anything.

Sam’s examples, checked: AWS’s Nvidia deal is a delivery commitment through 2028; neither company has disclosed the price or prepayment terms ([36Kr](https://eu.36kr.com/en/p/3993920426563209)). Oracle’s capital went into construction ahead of revenue, funded by debt and equity rather than cash flow.

## The last week: Nvidia, its guarantees and the debt loop (Dec 9–16)

The Huang scandal moved from a governance story to a financing story this week. Nvidia’s delayed 10-Q disclosed how far the chip supplier now stands behind its customers’ data centers, and the stock fell close to its 2026 low.

| Date | What happened | Why it matters for this analysis |
| --- | --- | --- |
| Dec 9 | Nvidia files its 10-Q five days late, citing more than one material weakness in internal controls ([ABC15 / Scripps](https://www.abc15.com/business/company-news/late-nvidia-filings-reveal-year-old-subpoena-internal-failures-and-1-ceo-pay)) | The financial report itself is now part of the risk |
| Dec 9 | The 10-Q shows up to $118 billion of maximum guarantee exposure, $105 billion of it backing an OpenAI affiliate’s Ohio data-center leases, plus $32 billion of cloud service commitments to neoclouds ([TIKR](https://www.tikr.com/blog/nvidia-is-now-guaranteeing-up-to-105-billion-of-openais-data-center-leases)) | Nvidia carries part of the risk of new-build campuses, the capacity the new rules hit hardest |
| Dec 9 | The 10-Q discloses SEC, Justice and Commerce investigations, a December 2025 grand jury subpoena over Megaspeed, at least eight shareholder suits, and possible material fines over Taiwan chip deliveries ([Business Today](https://www.businesstoday.com.my/2026/12/10/nvidias-legal-troubles-deepen-with-grand-jury-subpoena-and-shareholder-suits/); [The Next Web](https://thenextweb.com/news/nvidia-probes-sec-doj-commerce-10-q-taiwan-fines-grand-jury)) | Export-control risk now attaches to the dominant AI chip vendor |
| Dec 9–10 | A US indictment alleges a Chinese executive working for Megaspeed diverted Nvidia AI chips to China, the first known Nvidia-related diversion prosecution ([ABC13](https://abc13.com/story/nvidia-releases-latest-quarterly-financial-report-delay/20139208/)) | Moves the China story from allegation to court |
| Dec 10 | Nvidia closes at $125.57, four cents above its 2026 low ([FourWeekMBA](https://fourweekmba.com/ai-nvidia-closes-4-cents-off-its-2026-low-5-worst-days-1-8t/)); down 8.13% for the week to $127.53 against an S&P 500 down 3.16% ([IBTimes](https://www.ibtimes.com.au/nvidia-shares-rebound-after-regulatory-concerns-1880475)) | About 47% below its Oct 6 record of $243.37 |
| Dec 10 | Sen. Adam Schiff calls out “opaque and circular debt structures” in AI, much of it off company books ([TIKR](https://www.tikr.com/blog/ai-has-a-lot-of-warning-signs-of-circular-debt-says-sen-adam-schiff-nvidias-financing-is-exhibit-a)) | Circular financing is now a congressional theme going into the new Congress |
| Dec 14 | Oracle’s debt reaches about $135 billion as capex is pulled forward ([Briefs](https://www.briefs.co/news/oracle-flags-cash-strain-as-ai-buildout-swells-debt-to-135-b/)) | The most debt-exposed hyperscaler keeps borrowing |

**The debt loop, in one line.** Nvidia invests in customers, guarantees their leases and buys cloud capacity from them; those customers borrow against the guarantees and buy Nvidia GPUs ([Dave Manuel](https://www.davemanuel.com/2026/11/14/nvidia-and-circular-financing-explained/)). It works while new campuses get built and filled. A permit delay or a tenant default sends the risk back to the supplier.

**What credit markets are pricing.** Debt tied to new build is being separated from debt backed by earnings. Reuters, using LSEG data, found data-center project bond spreads widened a median 118 basis points over three months, against 18 for the big cloud companies and 30 for chipmakers ([FourWeekMBA](https://fourweekmba.com/ai-coreweave-spreads-widened-37x-big-techs-as-ai-debt-splits/)). CoreWeave’s default insurance has risen to about 1,200 basis points, with some bond yields at 15–16% ([Private Equity Wire](https://www.privateequitywire.co.uk/?p=162200)).

**What it changes for FatSwarm’s argument.**

- **Single-vendor risk is now visible.** A customer whose whole plan rests on one supplier now carries that supplier’s export-control, legal and governance risk. A swarm that is not tied to one chip vendor is a hedge against it.
- **Output from existing capacity gets cheaper money.** Lenders are pricing earnings-backed capacity well above project risk. Raising output from megawatts already running and already earning strengthens exactly the cash flows lenders still trust.
- **The guarantees concentrate on new campuses.** Most of Nvidia’s guarantee exposure sits on one new Ohio campus. Anything that slows new campuses raises that risk; capacity already in service is outside it.

One caution for the deck: Huang left Nvidia in November and was later reinstated, and reports differ on the sequence. Use the filings and dates above, not a summary of his status.

## Who is exposed

*Diagram: The more capital waits on new build, the more the new rules hurt (exposure to the new rules · four groups)*

Less capital waiting on new build · More capital waiting on new build\
Helped · Powered, permitted · sites: colocation, · enterprise halls, · idle CPU fleets\
Exposed, cushioned · AWS, Microsoft, · Alphabet, Meta · Cash flow lets them · sweat existing fleets\
Exposed via demand · Nvidia · Paid when data · centers get built\
Most exposed · Oracle, CoreWeave, · other neoclouds · Debt-funded; power · contracted, not live\
FatSwarm moves output toward megawatts already energized · more AI per installed megawatt, no new permit, not tied to one chip vendor

Exposure rises with the share of a player’s capital that still needs a new permit, a new hookup or a new building before it earns. FatSwarm pulls the other way: it adds output to capacity that is already running.

## What FatSwarm changes for each player

FatSwarm moves the constraint from “can I build” to “how much do I get from what I already run”. Two of its properties matter here: it raises AI output per megawatt on installed hardware, and it is not tied to one vendor’s chips (the Alpha’s hardware search includes Intel servers and GPUs such as the H100). Neither needs a new permit, a new interconnection or a new building.

| Player | Their problem after the midterms | What FatSwarm offers | Pitch line |
| --- | --- | --- | --- |
| Oracle | Debt-funded build waiting on permits and power | Revenue from capacity already energized, while new halls wait | Earn on the megawatts you have, not the ones you are waiting for |
| CoreWeave, Nebius and other neoclouds | Contracted power not yet live; debt service due now | More output, and more contracts served, from active power | Close the gap between contracted and active power with software |
| AWS, Microsoft, Google, Meta | GPUs ordered for 2027–2028 may arrive before their sites; CPU fleets idle for AI | Put existing CPU fleets and older GPUs to work on AI; less dependence on one chip supply | Your installed base is a second AI fleet |
| Colocation and enterprise data centers | Cannot get new power; existing contracts are take-or-pay | License the swarm for their own halls through The Courant Group (planned; terms not final) | Your next data center is the one you already have |
| Nvidia | Orders slow when sites slow | A neutral or mixed effect: FatSwarm runs on GPUs too, but it also lets CPUs compete for AI work | Not a target customer; a reference point in the comparison |
| States and utilities | Voters want AI growth without new load | More AI per megawatt already on the grid | Growth that needs no new hookup |

The economic logic is the one in the FatSwarm brief: the scarce things are power and permission, and both are already paid for on existing sites. Power under take-or-pay contracts is paid whether or not it is used, so every extra token from the same megawatt is close to pure margin.

What to keep apart in any deck or letter: 2.5X an H200 per megawatt is measured (Gnat, Nov 19, 2026). The 10X Alpha goal, Mosquito’s 20X+ and Honey Bee’s 30X+ are targets. “Not tied to one vendor” describes the design and the Alpha’s search; it has not yet been shown at scale on GPUs.

## Installed fleets as AI capacity: depreciation and effective capacity

A mixed fleet of 2016–2023 servers put into the swarm delivers about 1.5 H200s of AI output for every megawatt it draws, with no hardware bought. Servers already on the books, many fully depreciated, become AI capacity that would otherwise be bought as new GPUs in new buildings. Only the 2.5X on Xeon 6 is a measurement; the other generations are modelled from it.

*Chart: Every server CPU since 2016 beats an H200 per megawatt in the swarm (scenario model: Intel and AMD spec-sheet memory bandwidth and TDP; anchor measured Nov 19, 2026 (Gnat))*

Solid: measured (Gnat, Nov 19, 2026). Light: modelled from it by memory bandwidth per socket watt.\
Full swarm efficiency, as cells are allotted on a virtual CPU basis.\
AI output per megawatt, in H200s (1 = an H200)\
H200

**How the estimate is built.**

- **Anchor (measured):** Gnat ran at 2.5X an H200 in AI output per megawatt on current Xeon 6 (Granite Rapids) servers on AWS, Nov 19, 2026.
- **Swarm efficiency:** full. The swarm allots work on a virtual CPU basis, and it has been deployed across WebGPU, Metal and several Intel generations, so a fleet of unlike machines runs as one.
- **Memory:** handled by the swarm. Since Gnat, every swarm test has been set up so that no single cell can carry the model, so a server with less memory joins as cells like any other.
- **Older generations (modelled):** writing tokens is limited by memory speed, not arithmetic, so each generation is scaled by its memory bandwidth per socket watt relative to Xeon 6. Bandwidth and TDP are spec-sheet values.
- **H200 server:** about 10 kW and about $340,000 for an 8-GPU machine ([AMCompute](https://www.amcompute.com/managedgpus/h200.md)), so one megawatt of H200 is about 100 servers and $34 million.

**What a legacy fleet is worth as AI capacity.** Illustration: 10,000 two-socket servers, 10% Broadwell, 20% Skylake, 25% Cascade Lake, 25% Ice Lake, 20% Sapphire Rapids, drawing about 6.9 MW. The column is the share of each server’s time given to the swarm; the rest stays on the work it already does.

| Swarm share of fleet time | H200-equivalent MW | H200 servers matched | H200 GPUs matched | H200 capex not spent |
| --- | --- | --- | --- | --- |
| 30% | 3.1 | 312 | 2,496 | $106M |
| 50% | 5.2 | 520 | 4,159 | $177M |
| 100% (fleet retired from other work) | 10.4 | 1,040 | 8,319 | $354M |

**The depreciation effect.** Servers are typically depreciated over five to six years. A server that keeps earning as swarm capacity has a longer economic life, and the replacement trigger moves from “older than the book life” to “no longer worth its megawatt”. Even 2016 Xeons model at 1.08 H200s per megawatt, still ahead of the GPU, so that trigger can sit near ten years rather than five. Spread over a longer life, the same purchase costs less each year:

| Useful life | Annual depreciation per $1 billion of servers |
| --- | --- |
| 5 years | $200M |
| 6 years | $167M |
| 8 years | $125M |
| 10 years | $100M |

Whether a company may lengthen useful life on its books is an accounting judgement its auditors make from evidence of actual use. The stronger near-term effect is on capex: every H200 not bought for capacity the fleet already supplies is capital not spent, and a building not needed.

**Spot capacity on virtual CPUs.** A full Xeon 6 host on AWS spot (m8i.96xlarge, 384 vCPUs) averaged about $7.42 an hour ([Holori](https://calculator.holori.com/aws/ec2/m8i.96xlarge)). Assuming about 1.2 kW per host, that buys about 2.4 H200 GPUs of output: about $3.09 per H200-equivalent hour. H200 rental runs about $3.32 an hour per GPU on spot and $4.80 on demand ([Spheron](https://www.spheron.network/gpu-servers/h200/)). Rented spot CPUs therefore land at or just under GPU rental prices; their larger value is availability: capacity in any region within the hour, with no build, no permit and no single chip supplier, added and dropped as spot prices move.

**Owned, depreciated servers are where the money is.** With the hardware already paid for, the swarm’s cost is power. At $0.08 a kWh and a PUE of 1.3, a Skylake or Ice Lake fleet costs about $0.08–0.10 per H200-equivalent hour in energy, against about $1.10 an hour for an owned H200 GPU (purchase spread over five years, plus power).

**What the model still assumes.**

- The per-generation figures scale the Xeon 6 measurement by memory bandwidth per watt; replacing them with measured runs per generation would firm them up.
- GPUs (A100, H100) as swarm members are not in these figures.
- Enterprise and cloud fleets already carry their own work; the swarm share is what they can spare.
- Server wall power for older generations is approximated (0.45–0.95 kW per server).

## Who has the megawatts, and who has only the money

The US has about 65 GW of data centers running and about 58 GW under construction (Cleanview; Wood Mackenzie counts nearly 80 GW). So nearly as much power as the whole country runs today is being built on borrowed and pledged money, and the building now runs into moratoriums, interconnection queues and the pending federal bill on sites of 20 MW and up. The test of exposure is simple: how many megawatts a player has running against how many it has promised, and who is paying for the gap.

*Chart: Stargate has 15 GW planned for every GW running; xAI is already built out (company filings and earnings calls (Q3 2026 to Dec 14, 2026); Epoch AI (Stargate, Apr 2026); Cleanview (xAI operating MW, Dec 8, 2026))*

Blue: power operating now. Grey: contracted or planned, not yet running. Right: planned per operating GW.\
Gigawatts of data-center power

| Player | Running now | Contracted or planned | Money raised or committed | Exposure |
| --- | --- | --- | --- | --- |
| OpenAI Stargate | \~0.6 GW (Abilene, Apr 2026) | >9 GW by 2029 | $500B target, carried mostly by partners (Oracle, SoftBank, CoreWeave) and Nvidia guarantees | **Highest.** 15 GW promised per GW running; the buildout is someone else’s balance sheet |
| Oracle | Abilene \~1.2 GW, finished early | +4.5 GW leased for OpenAI | Debt \~$135B; FY27 capex $90–95B; $20B stock and notes this quarter; says funded through FY2030 | **High.** Free cash flow −$24.4B last quarter; backlog slipped from $664B to $638B |
| CoreWeave | 1.7 GW active | 4.6 GW contracted | 2026 capex $37–39B; Q3 interest $846M; net loss $709M | **High.** 2.9 GW still to build on debt larger than its market value |
| Nebius | 0.8–1 GW targeted by end-2026, some slipping to 2027 | >4 GW, 5 GW by year-end | 2026 capex \~$27B, 2027 $40–45B; Q3 prepayments covered >100% of new build | **Delivery risk, funding cushioned** by customer prepayments |
| IREN | 480 MW 2026 target; 1.2 GW in 2027 | 5 GW secured power | Debt $10.2B, mostly long convertibles; $9B committed financing; owns land and power | **Delivery risk, cushioned** by owned sites and signed interconnection |
| xAI | \~1.8 GW, the largest US campus running | \~2 GW | Raising \~$20B debt and equity; own gas turbines | **Built.** Little left to promise |
| AWS, Microsoft, Google | \~6.2, \~5.4, \~4.7 GW (Q1 2026 estimates) | Large, phased | Five hyperscalers raised $326B in stock and bonds through Oct 2026 | **Has capacity.** Cash flows carry the build |
| Meta | \~3.1 GW (Q1 2026 estimate) | Hyperion 5 GW, cost now >$50B; Prometheus 1 GW | Hyperion debt ($27B) sits in a Blue Owl vehicle, with Meta guaranteeing its value | **Has capacity, exposed off balance sheet** through the guarantee |

**Reading it.** The players with megawatts running, the hyperscalers and xAI, paid from cash flow and can slow the build without breaking anything. The players with mostly promises are the ones in the debt loop of the section above: Stargate, Oracle and CoreWeave each owe several times the power they run, financed against contracts with one another and with OpenAI. Nebius and IREN have the same gap on paper but lower funding risk, because customers prepay or the land and power are already theirs. Across the market, AI-linked borrowing passed $680 billion through October (Federal Reserve).

**Where FatSwarm meets this.** Running megawatts are what the swarm multiplies; promised megawatts are what it can stand in for. A player with operating sites can add AI output without a permit. A player whose unbuilt gigawatts meet a moratorium can serve part of the contracted demand from installed fleets and spot virtual CPUs instead (previous section), so the measure of risk shifts from gigawatts unbuilt to output undelivered.

Sources for this section: [CoreWeave Q3](https://baxtel.com/news/coreweave-tops-1-7gw-active-power-as-backlog-reaches-132-5b); [Oracle Q2 FY27](https://stockanalysis.com/news/orcl-q2-fy2027-earnings-beat/); [Epoch on Stargate](https://epoch.ai/blog/openai-stargate-where-the-us-sites-stand); [Nebius Q3](https://www.webpronews.com/nebius-q3-2026-prepayments-capex-2027-outlook/); [IREN Q1 FY27](https://www.nasdaq.com/articles/iren-iren-q1-2027-earnings-call-transcript); [Cleanview, US data centers](https://cleanview.co/public/data-centers/us); [DCD on Cleanview construction](https://datacenterdynamics.com/en/news/cleanview-us-data-center-construction-slows-in-q3-2026-following-record-breaking-q2); [Lambda Finance operator capacity](https://www.lambdafin.com/articles/largest-datacenter-operators-by-capacity-2026); [Axios on hyperscaler raises](https://axios.com/2026/10/29/ai-hyperscalers-stock-debt); [CNBC via FourWeekMBA on Hyperion cost](https://fourweekmba.com/ai-meta-hyperion-louisiana-50-billion-ai-capex-blue-owl-jv/); [AI debt issuance](https://cryptobriefing.com/global-ai-debt-issuance-record-599-billion/).

## Scenario: physical building stops, and only software can add capacity

Assume a complete stop: no new buildings, no new power connections, no new hardware in existing halls. Every megawatt that exists today is all there will be, and the only way to get more AI output is a software upgrade with FatSwarm. Under that rule the question flips. Money raised no longer buys capacity; it only services debt. The players with capacity are those who own running servers that the swarm can turn to AI work, and the players at risk are those who owe customers power they can no longer build.

**Two software gains, on hardware already running.**

- **On GPUs.** H100 and H200 servers typically run at 10–20% of their peak calculation rate. From the FatSwarm work on Metal and WebGPU, the team takes at least 60% of peak as a known, assumed basis for the swarm. Going from 10–20% to 60% is a 3–6X gain; this section uses 2.5X as the base case, below that range. This is a stated basis, not yet a measurement on H100 or H200 at scale.
- **On general-purpose servers.** About 1.5 H200s of AI output per megawatt for a mixed older fleet, from the installed-fleet section (modelled from the 2.5X measured on Xeon 6).

**The national picture.** About a third of US data-center power runs AI servers today (Gartner puts AI-optimised servers at 31% of consumption in 2026); roughly as much again runs general-purpose servers. On about 65 GW running, that is near 20 GW of AI servers and near 20 GW of general-purpose servers. With building stopped, and output measured in H200-equivalent GW:

| General-purpose server time given to the swarm | AI servers at 2.5X | Plus general-purpose servers | Total | Versus today’s \~20 |
| --- | --- | --- | --- | --- |
| 30% | \~50 | \~8.8 | \~59 | 2.9X |
| 50% | \~50 | \~14.6 | \~65 | 3.2X |
| 100% | \~50 | \~29 | \~79 | 3.9X |

At the 3–6X utilisation range for GPUs, the AI-server column alone becomes 60–120 GW. Either way, software on the fleet that exists outruns everything the \~58 GW under construction would have added, and those half-built sites become stranded.

*Chart: GPUs at 2.5X: CoreWeave nearly covers its contracts; Stargate still cannot (scenario model: running and contracted GW from the previous section; general-purpose share for hyperscalers assumed 50%; FatSwarm on legacy fleets 1.5 H200s/MW (installed-fleet section))*

**Who has capacity.**

- **AWS, Microsoft, Google, Meta.** They own both kinds of running server and sell spot virtual CPUs. In the base case each roughly 2.5–3X its AI output (AWS \~10 H200-equivalent GW, Microsoft \~8.8, Google \~7.6, Meta \~5.0) and becomes a seller to everyone who is short.
- **xAI.** Its 1.84 GW of GPUs become \~4.6 GW of output, about 2.3X what it planned to build. With nothing left to build, xAI turns from a buyer of capacity into a seller.
- **Colocation landlords and enterprises** (Equinix alone runs about 3 GW). Their tenants’ GPUs and general-purpose servers both gain, and the landlord’s power contracts gain value because no new power is coming.

**Who is at risk.** The GPU gain changes the order. Each of these owes customers power it can no longer build; what it can deliver is its running GPUs, upgraded:

| Player | Running GPUs | Deliverable at 2.5X | Owes | Covered at 2.5X | Covered at 3–6X |
| --- | --- | --- | --- | --- | --- |
| CoreWeave | 1.7 GW | \~4.3 GW | 4.6 GW | \~92% | 111–222% |
| Oracle for OpenAI | 1.2 GW | \~3.0 GW | \~5.7 GW | \~53% | 63–126% |
| Nebius | \~0.9 GW | \~2.3 GW | \~5 GW | \~45% | 54–108% |
| IREN | 0.48 GW | \~1.2 GW | 5 GW | \~24% | 29–58% |
| OpenAI Stargate | \~0.6 GW | \~1.5 GW | \~9 GW | \~17% | 20–40% |

CoreWeave moves from the most indebted shortfall to near-covered, and covered with room to spare at the utilisation range; its debt is then serviced by output from GPUs it already owns. Oracle and Nebius cover half at 2.5X and could cover everything at the top of the range; Oracle’s existing general-purpose cloud fleet is further upside not counted here. IREN and Stargate remain short in every case: they promised far more than they built, so the only way to meet those promises is to buy output from the sellers above. Nvidia still has no new halls to sell into, but the GPUs it has already shipped become worth more, which supports the collateral behind its guarantees.

**Depreciation in the stop.** With nothing replacing anything, every server’s life runs until it fails. Servers that software can upgrade keep earning; the value moves from new chips and new sites to the software layer and to whoever owns running megawatts. Contracts, land and grid allocations with no building on them lose most of their value.

**What this assumes.**

- The GPU gain (2.5X base, 3–6X range from 10–20% to 60% of peak) is the team’s stated basis from the Metal and WebGPU work, not yet a measurement on H100 or H200 at scale. It is applied to all running AI servers, including newer Blackwell-class machines whose utilisation headroom was not assessed separately.
- The hyperscaler split of 50% general-purpose servers is an assumption; none of them reports it. Gartner’s market-wide split supports roughly half.
- The 1.5 H200s per MW for general-purpose servers is the modelled mixed-fleet figure from the installed-fleet section; only Xeon 6 is measured, at 2.5X.
- “Owes” is contracted or secured power taken at face value and set against H200-equivalent output; whether a contract written in megawatts can be met with output is a question for each contract, as are delay and termination terms.

### Budgeted capex against a freeze, and what software and chips recover

The tables above count only power owed to customers. The larger number is what each company’s own capex budget was buying. AWS’s \~$220 billion for 2026 was meant to add roughly 4.4 GW of new AI capacity; in a freeze that money buys no new building. So for each player there are four answers, all in H200-equivalent GW:

1. **Budgeted:** today’s AI servers plus what one year of capex would have built (capex ÷ \~$50B per GW, filled with new chips at \~4X an H200 per MW).
2. **Freeze:** only today’s AI servers, run as today.
3. **FatSwarm:** the same servers upgraded by software (GPUs at 2.5X, general-purpose servers at half their time and 1.5 H200s per MW).
4. **FatSwarm + new chips in existing power:** Nvidia keeps delivering, and the capex budget is spent on chips alone (\~$26B per GW) to replace old GPUs inside the power already connected; FatSwarm runs on whatever old hardware remains. The energy budget stays fixed.

*Chart: Frozen, the giants keep 12–16% of what their budgets bought; FatSwarm restores 40–53% (scenario model: 2026 capex guidance (Oracle FY27; xAI and IREN approximate); $50B per GW all-in, $26B per GW hardware only; new chips 4X an H200 per MW (InferenceX, DeepSeek R1))*

AI output as a share of what one year of budgeted capex was buying (dashed line = 100%).\
Darkest: freeze, as run today. Next: + FatSwarm software. Next: + new Nvidia chips swapped into existing power.\
Outline: if FatSwarm's 2.5X also holds on the new chips (not yet assessed).\
Share of budgeted AI output (H200-equivalent)\
budget

| Player | Budgeted | Freeze | FatSwarm | + new chips | + FatSwarm on new chips too | Chip spend to refresh |
| --- | --- | --- | --- | --- | --- | --- |
| AWS ($220B) | 20.7 | 3.1 (15%) | 10.1 (49%) | 14.7 (71%) | 33.3 (161%) | \~$81B |
| Microsoft ($175B) | 16.7 | 2.7 (16%) | 8.8 (53%) | 12.8 (77%) | 29.0 (174%) | \~$70B |
| Google ($200B) | 18.4 | 2.35 (13%) | 7.6 (42%) | 11.2 (61%) | 25.3 (138%) | \~$61B |
| Meta ($138B) | 12.6 | 1.55 (12%) | 5.0 (40%) | 7.4 (59%) | 16.7 (133%) | \~$40B |
| Oracle ($93B, FY27) | 8.6 | 1.2 (14%) | 3.0 (35%) | 4.8 (56%) | 12.0 (140%) | \~$31B |
| CoreWeave ($38B) | 4.7 | 1.7 (36%) | 4.25 (90%) | 6.4 (136%) | 15.2 (321%) | \~$38B |
| Nebius ($27B) | 3.1 | 0.9 (29%) | 2.25 (74%) | 3.6 (118%) | 9.0 (290%) | \~$23B |
| xAI (\~$20B) | 3.4 | 1.84 (53%) | 4.6 (134%) | 5.75 (167%) | 10.4 (302%) | \~$20B |
| IREN (\~$9B) | 1.2 | 0.48 (40%) | 1.2 (100%) | 1.7 (143%) | 3.8 (317%) | \~$9B |

**What it shows.**

- **The freeze costs the hyperscalers most, relative to plan.** They had the largest budgets for new building, so frozen they keep only 12–16% of the output their 2026 budgets were buying. Their risk is not default but a budget that cannot become capacity.
- **FatSwarm alone restores 40–53% of plan for the hyperscalers, with no capex.** Microsoft and AWS recover half of a year’s budget in software.
- **Software and chips together, at fixed power.** Spending roughly a third of the budget on chips to refresh the GPU halls brings the hyperscalers to 59–77% of plan. If FatSwarm’s 2.5X also holds on the new chips, every player passes its budget, on the power it already has.
- **The smaller players were already mostly built relative to one year’s budget,** so FatSwarm alone puts xAI and IREN at or above plan and CoreWeave at 90%. Against what they owe customers (the table above), IREN is still short; CoreWeave and Nebius become covered once new chips go into their existing halls.
- **Capex per unit of output.** FatSwarm’s gain comes with no hardware purchase; the chip refresh costs \~$26B per GW of halls refreshed. Where the two are combined, the software multiplies what the chips buy.

**What this adds to the assumptions.**

- Budgeted capacity uses one year of capex at \~$50B per GW all-in (Nvidia’s own figure is $50–60B; Bernstein’s is \~$35B). A lower cost per GW raises the budgeted bar and lowers every percentage.
- New chips at \~4X an H200 per MW is from SemiAnalysis InferenceX (GB300 NVL72 against H200, DeepSeek R1, 4.1–4.9X). Nvidia claims 10–50X on other workloads; at 10X the freeze and FatSwarm shares fall by more than half and the refresh shares stay about the same.
- Rack-scale chips such as GB300 NVL72 need liquid cooling. Halls built for air-cooled Hopper may need physical work to take them, which a strict freeze would block; there, only air-cooled servers could be swapped in.
- Stargate is left out of this view: its capacity overlaps with Oracle’s and CoreWeave’s. xAI’s and IREN’s budgets are approximations (a \~$20B raise; \~$9B committed financing).

Sources: [Amazon, Alphabet and Microsoft 2026 capex](https://fourweekmba.com/ai-amazon-google-microsoft-guide-to-590b-the-week-in-quotes/); [Meta capex](https://www.emarketer.com/content/big-tech-s-ai-spending-spree-lives-dies-on-enterprise-demand); [Oracle FY27 capex](https://stockanalysis.com/news/orcl-q2-fy2027-earnings-beat/); [Huang on $50–60B per GW](https://247wallst.com/cards/huang-is-putting-a-price-tag-on-the-buildout-50-billion-to-nvda-podcast-episode-01m2krcfs9nb6p8tknnyhph29r); [Bernstein on cost per GW](https://www.investing.com/news/stock-market-news/how-much-does-a-gw-of-data-center-capacity-actually-cost-4314046); [InferenceX GB300 vs H200](https://inferencex.semianalysis.com/compare/gb300-vs-h200); [Nvidia on tokens per megawatt](https://blogs.nvidia.com/blog/data-blackwell-ultra-performance-lower-cost-agentic-ai/).

Sources: [Gartner, data-center electricity 2026](https://www.gartner.com/en/newsroom/press-releases/2026-06-10-gartner-says-data-center-electricity-demand-to-grow-26-percent-in-2026); [Network World on Gartner AI share](https://www.networkworld.com/article/4193996/gartner-data-center-electricity-consumption-to-grow-26-in-2026.html); other figures from the previous section’s sources.

## Open questions to settle before this goes in front of partners

- [ ] Prepayment: did AWS or anyone else prepay Nvidia? No public source found; the AWS deal is a delivery commitment with undisclosed price. Use “committed”, not “prepaid”, unless a filing says otherwise.
- [ ] Existing-facility scope: Hawley’s bill covers upgrades to existing AI data centers too. If that language survives, even “run more on what you have” may need care where an upgrade means new hardware. FatSwarm as software on installed hardware is the strongest form of the argument.
- [ ] Take-or-pay share: the FatSwarm research cites 60–85% floors on colocation power. Confirm the figure and source before quoting it to operators.
- [ ] Courant Group licensing terms for data-center owners are still marked planned and not final in the FatSwarm brief.
- [ ] Federal path: the new Congress sits in January 2027. Watch whether a federal bill pre-empts or adds to state moratoriums.

## Sources

News and filings as linked in each section, read 16 Dec 2026. FatSwarm figures as measured on Nov 19, 2026.

- [AP via OPB: AI data centers took a beating in the midterm elections](https://www.opb.org/article/2026/11/06/ai-data-centers-took-a-beating-in-the-midterm-elections-a-reckoning-may-be-ahead-for-tech-giants/)
- [Ballotpedia: states with active data-center moratoriums](https://news.ballotpedia.org/2026/12/03/five-states-have-active-moratoriums-on-data-center-permitting-or-tax-incentives/)
- [ppc.land: Hawley moratorium bill](https://ppc.land/hawley-bill-would-halt-ai-data-center-construction-for-a-year/)
- [Texas Tribune: what happens to Texas data centers now](https://www.texastribune.org/text/251572/)
- [Willkie: FERC large-load show cause orders](https://www.willkie.com/publications/2026/06/ferc-directs-grid-operators-to-reform-procedures-for-large-loads-connecting-to-the-bulk-transmission)
- [TechCrunch: Amazon triples its Nvidia order](https://techcrunch.com/2026/08/26/amazon-just-tripled-its-order-of-nvidia-chips-over-surging-demand/)
- [The Register: Oracle fiscal 2026 capex](https://theregister.com/paas-and-iaas/2026/06/11/oracles-ai-datacenter-splurge-gives-investors-the-capex-jitters/5254035)
- [FourWeekMBA: CoreWeave backlog and power](https://fourweekmba.com/coreweave-stock/)
- [Tom’s Hardware: Big Tech capex $725 billion](https://www.tomshardware.com/tech-industry/big-tech/big-techs-ai-spending-plans-reach-725-billion)
- [Fortune: hardware depreciation](https://fortune.com/2026/04/15/data-centers-hyperscalers-spending-billions-on-hardware-thats-worthless-in-3-years/)
