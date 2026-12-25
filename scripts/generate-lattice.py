#!/usr/bin/env python3
# SPDX-License-Identifier: MPL-2.0
"""Generate JSON-LD + index + llms.txt from lattice/lattice.deed (canonical SCM)."""
import json,pathlib,re,sys
r=pathlib.Path(__file__).resolve().parent.parent
text=(r/"lattice/lattice.deed").read_text()
# tokenise s-expressions (strings, atoms, parens, ; comments)
toks=[];i=0
while i<len(text):
 c=text[i]
 if c==';':
  while i<len(text) and text[i]!='\n': i+=1
 elif c in '()': toks.append(c);i+=1
 elif c=='"':
  j=i+1;s=''
  while text[j]!='"':
   if text[j]=='\\': s+=text[j+1];j+=2
   else: s+=text[j];j+=1
  toks.append(('str',s));i=j+1
 elif c.isspace(): i+=1
 else:
  j=i
  while j<len(text) and not text[j].isspace() and text[j] not in '()': j+=1
  toks.append(text[i:j]);i=j
pos=0
def parse():
 global pos;t=toks[pos];pos+=1
 if t=='(':
  out=[]
  while toks[pos]!=')': out.append(parse())
  pos+=1;return out
 return t[1] if isinstance(t,tuple) else t
form=parse();assert form[0]=='lattice',form[0]
nodes=[];edges=[];meta={}
it=iter(form[1:])
for item in form[1:]:
 if isinstance(item,str) and item.startswith(':'): meta[item[1:]]=next(it) if False else None
# simpler: walk top level
meta={};nodes=[];edges=[];items=form[1:];k=0
while k<len(items):
 it=items[k]
 if isinstance(it,str) and it.startswith(':'): meta[it[1:]]=items[k+1];k+=2
 elif isinstance(it,list) and it[0] in ('node','edge'):
  d={};j=1
  while j<len(it): d[it[j][1:].replace('-','_')]=it[j+1];j+=2
  (nodes if it[0]=='node' else edges).append(d);k+=1
 else: k+=1
ids={n['id'] for n in nodes};errs=[e for e in edges if e['from'] not in ids or e['to'] not in ids or not e.get('provenance')]
assert not errs,errs
lat={"schema":"prover-images-lattice/1","generated":meta.get('generated'),"repo_head":meta.get('repo-head'),"nodes":nodes,"edges":edges}
(r/"lattice/lattice.json").write_text(json.dumps(lat,indent=2)+"\n")
ld={"@context":{"@vocab":"https://stuff-of-awe.github.io/prover-images/lattice#","prov":"http://www.w3.org/ns/prov#"},
 "@graph":[{"@id":n['id'],"@type":n['kind'],**{k:v for k,v in n.items() if k not in('id','kind')}} for n in nodes]+
 [{"@type":"Edge",**e} for e in edges]}
(r/"lattice/lattice.jsonld").write_text(json.dumps(ld,indent=2)+"\n")
imgs=[n for n in nodes if n['kind']=='image']
(r/"lattice/index.json").write_text(json.dumps({"schema":"prover-images-index/1","generated":meta.get('generated'),"arch":"linux/amd64","images":imgs},indent=2)+"\n")
print(f"generated nodes={len(nodes)} edges={len(edges)} images={len(imgs)} from lattice.deed")

# Idris2 projection: same nodes/edges as typed data + proof.
# lattice/idris2/Lattice.idr proves checker-True => WellFormed
# (endpoints declared, provenance/rel non-empty, ids duplicate-free,
# image digests exactly sha256:+64 lower-case hex).
# Proof is split into per-node/per-edge definitions: one giant nested
# proof term OOM-killed the elaborator (verified 24/12/2026), and
# whole-lattice checker reflection does not evaluate at this scale.
kind_map={'repository':'Repository','registry':'Registry','image':'Image','absent-project':'AbsentProject'}
def idr_str(s): return '[' + ','.join("'" + c.replace(chr(92),chr(92)*2).replace("'",chr(92)+"'") + "'" for c in s) + ']'
hexchars="0123456789abcdef"
def elem_proof(c):
    i=hexchars.index(c); return "(" + "There ("*i + "Here" + ")"*i + ")"
def allhex_proof(hexs):
    if not hexs: return "AllHexNil"
    return f"(AllHexCons {elem_proof(hexs[0])} {allhex_proof(hexs[1:])})"
def node_ok(n):
    if n['kind']=='image':
        hexs=n['digest'][len("sha256:"):]
        return f"(ImageOk (MkDigestShape {idr_str(hexs)} Refl {allhex_proof(hexs)} Refl))"
    return {'repository':'(NonImageOk)','registry':'(RegistryOk)','absent-project':'(AbsentOk)'}[n['kind']]
ids=[n['id'] for n in nodes]
def id_in(x):
    i=ids.index(x); return "(" + "ThereId ("*i + "HereId" + ")"*i + ")"
def not_in(x, rest):
    if not rest: return "(notInNil)"
    return f"(notInCons (textNotEq Refl) {not_in(x, rest[1:])})"
lines=["-- SPDX-License-Identifier: MPL-2.0",
"||| GENERATED from lattice/lattice.deed by scripts/generate-lattice.py.",
"||| Do not hand-edit: edit the deed and regenerate.",
"||| Proof split per node/edge: one nested proof term OOM-killed",
"||| the elaborator, and whole-lattice checker reflection does",
"||| not evaluate in the typechecker at this scale (24/12/2026).",
"module LatticeData","","import Lattice","import Data.List.Elem","","%default total",""]
for i,n in enumerate(nodes):
    dig=f"(Just {idr_str(n['digest'])})" if n.get('digest') else "Nothing"
    lines+=[f"-- {n['id']}" + (f" {n['digest']}" if n.get('digest') else ""),
            "public export %tcinline",f"node{i} : Node",
            f"node{i} = MkNode {idr_str(n['id'])} {kind_map[n['kind']]} {dig}","",
            f"nodeOk{i} : NodeOk LatticeData.node{i}",
            f"nodeOk{i} = {node_ok(n)}",""]
lines+=["public export %tcinline","latticeNodes : List Node",
        "latticeNodes = [" + ", ".join(f"node{i}" for i in range(len(nodes))) + "]",""]
for i,e in enumerate(edges):
    lines+=[f"-- {e['from']} -{e['rel']}-> {e['to']} ({e['provenance']})",
            "public export %tcinline",f"edge{i} : Edge",
            f"edge{i} = MkEdge {idr_str(e['from'])} {idr_str(e['to'])} {idr_str(e['rel'])} {idr_str(e['provenance'])}","",
            f"edgeOk{i} : EdgeOk LatticeData.latticeNodes LatticeData.edge{i}",
            f"edgeOk{i} = MkEdgeOk {id_in(e['from'])} {id_in(e['to'])} (MkNonEmpty '{e['rel'][0]}') (MkNonEmpty '{e['provenance'][0]}')",""]
lines+=["public export %tcinline","latticeEdges : List Edge",
        "latticeEdges = [" + ", ".join(f"edge{i}" for i in range(len(edges))) + "]",""]
# suffix nodup proofs, one definition each
for i in range(len(nodes)-1,-1,-1):
    suffix=", ".join(f"LatticeData.node{j}" for j in range(i,len(nodes)))
    nxt=f"nodup{i+1}" if i+1<len(nodes) else "NoDupNil"
    lines+=[f"nodup{i} : NoDupIds [{suffix}]",
            f"nodup{i} = NoDupCons {not_in(nodes[i]['id'], nodes[i+1:])} {nxt}",""]
def chain(cons,nil,names):
    out=nil
    for nm in reversed(names): out=f"({cons} {nm} {out})"
    return out
lines+=["||| The receipt: typechecking this module verifies every",
"||| endpoint is declared, relation/provenance non-empty, ids",
"||| duplicate-free, image digests sha256: + 64 lower-case hex.",
"public export",
"latticeWellFormed : WellFormed LatticeData.latticeNodes LatticeData.latticeEdges",
"latticeWellFormed = MkWellFormed "
 + chain("AllNodesOkCons","AllNodesOkNil",[f"nodeOk{i}" for i in range(len(nodes))])
 + " nodup0 "
 + chain("AllEdgesOkCons","AllEdgesOkNil",[f"edgeOk{i}" for i in range(len(edges))]),""]
(r/"lattice/idris2/LatticeData.idr").write_text("\n".join(lines))
print(f"generated LatticeData.idr nodes={len(nodes)} edges={len(edges)}")
