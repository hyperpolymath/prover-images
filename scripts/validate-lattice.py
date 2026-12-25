#!/usr/bin/env python3
# SPDX-License-Identifier: MPL-2.0
import json,pathlib,sys
r=pathlib.Path(__file__).resolve().parent.parent
lat=json.loads((r/"lattice/lattice.json").read_text()); idx=json.loads((r/"lattice/index.json").read_text())
ids={n["id"] for n in lat["nodes"]}; errs=[]
if len(ids)!=len(lat["nodes"]): errs.append("duplicate node id")
for e in lat["edges"]:
 for k in ("from","to"):
  if e[k] not in ids: errs.append(f"dangling {k} {e[k]}")
 if not e.get("provenance"): errs.append("edge without provenance")
imgs=[n for n in lat["nodes"] if n["kind"]=="image"]
if len(imgs)!=13: errs.append(f"images {len(imgs)} != 13")
if len(idx["images"])!=13: errs.append("index != 13")
for n in imgs:
 if "@sha256:" not in n["reference"] or len(n["digest"])!=71: errs.append(f"bad digest {n['id']}")
print(f"nodes={len(lat['nodes'])} edges={len(lat['edges'])} images={len(imgs)} errors={len(errs)}")
for e in errs: print("ERR",e)
sys.exit(1 if errs else 0)
