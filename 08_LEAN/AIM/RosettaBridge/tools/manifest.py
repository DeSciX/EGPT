#!/usr/bin/env python3
"""The shadow folder's manifest, for tools/build.sh. When `lake-manifest.json` is missing in the
shadow folder it is written here, without `lake update`: a path entry for each `require` of the
lakefile, then the entries of each required package's own manifest, as inherited. Then every
`require` must have an entry of its name and folder; a missing one is named and the script fails.
Usage: manifest.py <lakefile.lean> <shadow folder>"""
import json, os, re, sys
lakefile, D = sys.argv[1:3]
reqs = re.findall(r'^require\s+(\S+)\s+from\s+"([^"]+)"', open(lakefile).read(), re.M)
mf = os.path.join(D, "lake-manifest.json")
if not os.path.exists(mf):
    pk = [{"type": "path", "scope": "", "name": n, "manifestFile": "lake-manifest.json", "inherited": False,
           "dir": d, "copy": False, "configFile": "lakefile.lean"} for n, d in reqs]
    for n, d in reqs:
        sub = os.path.join(D, d, "lake-manifest.json")
        if not os.path.exists(sub): continue
        for e in json.load(open(sub))["packages"]:
            if e["name"] not in [p["name"] for p in pk]: pk.append({**e, "inherited": True})
    json.dump({"version": "1.3.0", "packagesDir": ".lake/packages", "packages": pk, "name": "«rosetta-bridge»",
               "lakeDir": ".lake", "fixedToolchain": False}, open(mf, "w"), indent=1, ensure_ascii=False)
    print(f"manifest: written, {len(pk)} entries")
have = {(e["name"], e.get("dir")) for e in json.load(open(mf))["packages"]}
missing = [n for n, d in reqs if (n, d) not in have]
for n in missing: print(f"MANIFEST: {mf} has no entry for the `require` of {n}")
print(f"manifest: {len(reqs)} `require` lines, {len(missing)} without an entry")
sys.exit(1 if missing else 0)
