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
