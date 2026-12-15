// One line per slot (`ACCEPTED|FILLED|OPEN id: missing … | found …`) and the three totals.
// The states are computed by `src/slots.mjs`, the same owner `build.mjs` uses. Exit 0 always.
import { readAll, report } from './src/slots.mjs';

try {
  console.log(report(await readAll()).join('\n'));
} catch (e) {
  console.log(`check.mjs could not compute the slots: ${e?.stack ?? e}`);
}
process.exitCode = 0;
