// The prose around the slots, section by section, in the manifest's order. A string is HTML; a
// `{ slot }` is the place of that slot. `build.mjs` refuses a section whose slots are not exactly
// the manifest's, in the manifest's order. `h` cuts Lean from source (and fails the build, naming
// the declaration, when one is not found) and checks every JavaScript name against the port.

const WAIT = '<div data-out><p class="waiting">This instrument has not run. It needs <code>app.js</code>, <code>compute.js</code> and the <code>js/</code> folder beside this page, served together.</p></div>';
const WAIT_PLAIN = '<div data-out><p class="waiting">This instrument has not run. It needs the script files that sit beside this page, served together with it.</p></div>';
/** an instrument's frame; `plain` leaves the code font out of the message a new reader may meet */
export const instrument = (id, caption, wants, plain = false) => `<figure class="instrument" id="${id}"><figcaption>${caption}</figcaption>${wants ? `<div class="controls" data-controls="${wants}"></div>` : ''}${plain ? WAIT_PLAIN : WAIT}</figure>`;

export function sections(h) {
  const L = (module, name) => h.lean(module, name);
  return {
    idea: [
      { slot: 'idea.id' },
    ],

    station: [
      `<p>The paper sets the blackbody problem in a bus station. Its own list of correspondences:</p>
<blockquote>${h.paperList}<footer>“Without Attraction There Is Nothing”, from the section “A Blackbody Thought Experiment: The Blackbody Bus Station”. Cut from the paper's source by the build.</footer></blockquote>
<p class="bridge">${h.bridge}</p>
<p>Here the station is read as one row: one budget of N energy units, and the passengers 1 to N. The objects of the station, as the library and its JavaScript port name them:</p>
<div class="tablebox"><table class="wide">
<thead><tr><th>The station</th><th>The physics</th><th>In Lean (Rosetta)</th><th>What it is</th></tr></thead>
<tbody>
<tr><td>the station</td><td>the cavity</td><td><code>Fin N</code><br><span class="small">port: a row of N cells, ${h.js('Foundation.Cells', 'new Foundation.Cells(N)')}</span></td><td>one budget of N energy units, a row</td></tr>
<tr><td>the budget</td><td>the temperature</td><td>the budget N itself</td><td>no object beside the row</td></tr>
<tr><td>a bus: a prime</td><td>a mode</td><td>${h.name('Laws/Planck', 'Planck.Mode')}, ${h.name('Laws/PlanckFold', 'PlanckFold.NonFirst', 'PlanckFold.NonFirst z')}<br><span class="small">port: ${h.js('Planck.Mode', 'Planck.Mode(p)')}, ${h.js('PlanckFold.NonFirst', 'PlanckFold.NonFirst(z)')}</span></td><td>an atom's family: p values, the first set apart</td></tr>
<tr><td>a ticket in use: one passenger riding one leg</td><td>a quantum</td><td>${h.name('Foundation/Atoms', 'EntropyNat.Inst', 'EntropyNat.Inst p N')}<br><span class="small">port: ${h.js('Foundation.Atoms.Inst', 'Foundation.Atoms.Inst(p, N)')}</span></td><td>a stop with a place among p's entries in the stop's own record</td></tr>
<tr><td>a passenger</td><td>a whole number</td><td>${h.name('Foundation/Number', 'EntropyNat')}<br><span class="small">port: the stop n, a BigInt</span></td><td>a count; its journey is its prime factors</td></tr>
<tr><td>a passenger's journey</td><td>the record</td><td>${h.name('Foundation/Atoms', 'EntropyNat.ownRecord', 'ownRecord')}<br><span class="small">port: ${h.js('Foundation.Atoms.ownRecord', 'Foundation.Atoms.ownRecord(m)')}, ${h.js('Foundation.recordOfStop', 'Foundation.recordOfStop(n)')}</span></td><td>the stop as its atoms; nobody factors it</td></tr>
<tr><td>units left over</td><td>the carried part</td><td>${h.name('Laws/Planck', 'Planck.DigitsByStep')}, ${h.name('Laws/Planck', 'Planck.DigitsByStep')}<br><span class="small">port: ${h.js('Planck.Digits', 'Planck.Digits(c, N)')}, ${h.js('Planck.Left', 'Planck.Left(c, d, N)')}</span></td><td>whole units; the digits of N in base p</td></tr>
<tr><td>the whole timetable</td><td>the spectrum</td><td>${h.name('Laws/PlanckSpectrum', 'Planck.spectrum')}, ${h.name('Laws/PlanckSpectrum', 'Planck.energy_sum')}<br><span class="small">port: ${h.js('PlanckSpectrum.spectrum', 'PlanckSpectrum.spectrum(N)')}, ${h.js('PlanckSpectrum.energy_sum', 'PlanckSpectrum.energy_sum(c, N)')}</span></td><td>every family at once</td></tr>
</tbody></table></div>`,
      { slot: 'station.budget' },
      { slot: 'station.level' },
      { slot: 'station.units' },
      `<h3 id="law-at-the-station">The law at the station</h3>
<p>Offered a mode of p values, each of the station's units belongs to a ticket for the bus (a quantum, with a symbol that is not the first value), or it is left over. In numbers: N = tickets × (p − 1) + left.</p>
<p class="note"><strong>Lean proves; JavaScript evaluates.</strong> The instruments on this page run the library's JavaScript port. The port computes both sides of a Lean statement at the arguments you pick, in exact whole numbers, and walks an Equiv out and back over every thing. That is an evaluation at those arguments; it is not a proof. Lean does not run in this page.</p>
<p class="small">The instrument for this law is <a href="#inst-station">at the front of the page</a>.</p>`,
      { slot: 'station.step' },
      { slot: 'station.quanta' },
      `<p>The passengers 1 to N, each with its journey, the tickets for bus p marked. The tickets in use are those marks (${h.name('Laws/Planck', 'Planck.ridesInstByStep')}, ${h.name('Laws/Planck', 'Planck.ridesByStep_own')}). The step on the journeys (${h.name('Foundation/Atoms', 'EntropyNat.instStep')}): the passengers that hold a ticket for bus p are the passengers of the station one level up.</p>
${instrument('inst-records', 'Instrument · the passengers and their journeys', 'N p')}`,
      { slot: 'station.record-step' },
      { slot: 'station.law' },
      { slot: 'station.digits' },
      { slot: 'station.mode' },
    ],

    path: [
      { slot: 'path.boxes' },
      { slot: 'path.entropy' },
      { slot: 'path.rate' },
      { slot: 'path.temperature' },
      `<h3 id="textbook-form">The textbook form, and the exact form</h3>
<p>The textbook: mean energy per mode = hf / (e<sup>hf/kT</sup> − 1), reached in the paper by Stirling's approximation. The exact form at a power of the mode: p<sup>C</sup> = tickets × (p − 1) + 1 (${h.name('Laws/PlanckFold', 'PlanckFold.fold')}, ${h.name('Laws/PlanckFold', 'PlanckFold.fold_count')}, ${h.name('Laws/Planck', 'Planck.head_is_fold')}). Read p for the textbook's exponential and the two forms differ by exactly one unit; at a general budget they differ by the left.</p>
<p>Reading p as the textbook's exponential is a definition laid on the Equiv; the page makes no statement about a limit.</p>
${instrument('inst-fold', 'Instrument · the exact form at a power of the mode', 'p')}`,
      { slot: 'path.mean' },
      { slot: 'path.fold-station' },
      { slot: 'path.exponent' },
      `<h3 id="every-family">Every family at once: the spectrum</h3>
<p>The station is one object: its passengers joined. Its journey is the passengers' own journeys joined. ${h.name('Laws/PlanckSpectrum', 'Planck.spectrum')}: a ticket in a passenger's journey is a bus with one of that bus's tickets in use; the Equiv reads no count. ${h.name('Laws/PlanckSpectrum', 'Planck.mode_part')}, ${h.name('Laws/PlanckSpectrum', 'Planck.energy_sum')}: in any cost that adds on products, the cost of the station is the sum over its buses of tickets × the bus's cost.</p>
${instrument('inst-spectrum', 'Instrument · the tickets collected by each bus', 'N cost')}`,
      { slot: 'path.spectrum' },
      { slot: 'path.spectrum-modes' },
      { slot: 'path.density' },
      { slot: 'path.law' },
    ],

    carry: [
      `<p>For the chosen N and p: the textbook's form with the left dropped, against N; the exact form; and the part between them, as the named cells of the first instrument.</p>
${instrument('inst-carry', 'Instrument · the textbook form, and the unit it rounds away', 'N p')}
<p>The same shape in familiar places, from <code>Rosetta/Tests/CarryBit.lean</code>: the product rule's corner cell, the triangle against half the square. The file's own table of each form, its Equiv and the part left off:</p>
${h.carryTable}
<p class="small">The table is cut from the closing comment of <code>Rosetta/Tests/CarryBit.lean</code>. Each form has a refused control on named cells, also cut from that file:</p>
${['product_control', 'triangle_control', 'legendre_control'].map((n) => L('Tests/CarryBit', `CarryBit.${n}`)).join('\n')}`,
      { slot: 'carry.forms' },
      { slot: 'carry.exchange' },
    ],

    thermo: [
      `<p class="draft">Draft reading, for the author's correction</p>
<p class="reading">“An Equiv is a reversible map: each side can be recovered from the other, so nothing is erased across it and nothing is created.”</p>
${h.cite([['Foundation/Basics', 'Equiv'], ['Foundation/Counted', 'Counted.count_congr']])}
<p class="reading">“Every step of the derivation here is of that kind. The row offered a mode is its whole quanta and a leftover: in = out + carried, and the carried part is an object with a count.”</p>
${h.cite([['Foundation/Basics', 'quantaAndLeftover'], ['Laws/Planck', 'Planck.belowStep'], ['Laws/Planck', 'Planck.byStep_count']])}`,
      { slot: 'thermo.reversible' },
      `<p class="reading">“The textbook's limit drops the carried part. Dropping it is an erasure: the two sides are no longer the same object, and the difference is exactly the units left off.”</p>
${h.cite([['Laws/PlanckFold', 'PlanckFold.fold_count']], 'and the refused controls in <code>Rosetta/Tests/CarryBit.lean</code>, shown in <a href="#carry">the section before this one</a>')}
<p class="reading">“Landauer's principle says an erasure is paid for. Read here: the only steps that cost are the ones that are not Equivs, and the derivation has none.”</p>
<div class="cite"><span>Rests on</span> no statement in the library is Landauer's principle; this sentence is the reading.</div>`,
      { slot: 'thermo.landauer' },
      `<p class="reading">“Maxwell's demon sorts molecules by knowing which is which. At the station the knowing is the stop's own record: which buses serve a stop is held by the stop, as its atoms, and the id of a thing is as long as its entropy. The demon's notebook is that record, and it is counted.”</p>
${h.cite([['Foundation/Atoms', 'EntropyNat.ownRecord'], ['Source', 'Source.ownPrimes'], ['Object', 'HasSpace.unaryId'], ['Source', 'Source.noShorterCode']])}`,
      { slot: 'thermo.demon' },
      `<p class="reading">“What the library does not hold: any model of what finding a record costs, any statement of Landauer's bound in energy units per bit, any temperature other than the budget.”</p>`,
      { slot: 'thermo.reading' },
    ],

    web: [
      { slot: 'web.js' },
      { slot: 'web.copy' },
      { slot: 'web.lean' },
      h.kernel,
    ],
  };
}

/** what the kernel instrument is, in one plain sentence; `check-default.mjs` looks for it on the page */
export const KERNEL_SENTENCE = 'An independent checker re-verifies here the proof terms Lean produced at build time: the source is not run again, but the reductions behind each decide are.';

/** the instruments, as the closing account lists them */
export const INSTRUMENTS = [
  ['A budget and one bus', 'Planck.stationOwn, Planck.own_count'],
  ['The passengers and their journeys', 'Foundation.recordOfStop, Foundation.Atoms.instStep, Planck.instances_step, Planck.rides_own'],
  ['The exact form at a power of the mode', 'PlanckFold.fold_count, Planck.fold_is_station'],
  ['The textbook form, and the unit it rounds away', 'Planck.stationOwn, Planck.own_count'],
  ['The tickets collected by each bus', 'PlanckSpectrum.spectrum, PlanckSpectrum.energy_sum'],
];
