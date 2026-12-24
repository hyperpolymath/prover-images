-- SPDX-License-Identifier: MPL-2.0
||| Idris2 schema for the lattice deed. NOT typechecked here: no idris2
||| on this machine (checked 24/12/2026). CI idris2 image is the checker.
module Lattice
public export
data NodeKind = Repository | Registry | Image | AbsentProject
public export
record Node where
  constructor MkNode
  id, label : String
  kind : NodeKind
public export
record Edge where
  constructor MkEdge
  from, to, rel, provenance : String
||| Well-formedness: every edge endpoint is a declared node, provenance non-empty.
public export
data WellFormed : List Node -> List Edge -> Type where
  WF : (ns : List Node) -> (es : List Edge) -> WellFormed ns es
