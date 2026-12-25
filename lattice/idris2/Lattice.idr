-- SPDX-License-Identifier: MPL-2.0
||| Idris2 schema for the lattice deed, with teeth.
|||
||| `WellFormed ns es` is a semantic claim, not a label: every edge
||| endpoint is a declared node id, every edge carries non-empty
||| relation and provenance strings, node ids are duplicate-free, and
||| every image node carries a digest of the exact shape
||| `sha256:` followed by 64 lower-case hex characters (non-image
||| nodes carry no digest).
|||
||| Two routes establish the claim: `checkLattice` is a boolean
||| checker and `checkLatticeSound` proves a `True` result implies
||| the semantic claim; and the generated LatticeData module carries
||| a direct constructive proof term (checker reflection does not
||| evaluate in the typechecker at lattice scale, verified
||| 24/12/2026). A dangling endpoint cannot be proved either way:
||| see Mutants/MutantDanglingEdge.idr, which must fail.
|||
||| Typechecked 24/12/2026 with Idris 2 0.8.0 from the pinned image
||| ghcr.io/hyperpolymath/prover-images/idris2@sha256:42259900e0bd4e023073e4c10a5d6b64a6dee7d676fe842760dc4c5117bdbfdc
||| (layers extracted and run in a chroot; no container runtime on
||| that machine). CI should use the same pinned image.
module Lattice

import Data.List
import Data.List.Elem

%default total

public export
data NodeKind = Repository | Registry | Image | AbsentProject

||| Text is a character list, not String: string literals do not
||| reduce under `unpack` in the typechecker, so a reflected proof
||| over String fields cannot compute. Character lists compute.
public export
Text : Type
Text = List Char

public export
record Node where
  constructor MkNode
  id : Text
  kind : NodeKind
  digest : Maybe Text

public export
record Edge where
  constructor MkEdge
  from : Text
  to : Text
  rel : Text
  provenance : Text

------------------------------------------------------------------------
-- Semantic predicates (what WellFormed actually asserts)
------------------------------------------------------------------------

||| The id is declared by some node in the list.
public export
data NodeIdIn : Text -> List Node -> Type where
  HereId  : {n : Node} -> {ns : List Node} -> NodeIdIn (id n) (n :: ns)
  ThereId : {x : Text} -> {n : Node} -> {ns : List Node} ->
            NodeIdIn x ns -> NodeIdIn x (n :: ns)

||| Text with at least one character, witnessed by its head.
public export
data NonEmptyText : Text -> Type where
  MkNonEmpty : {cs : List Char} -> (c : Char) -> NonEmptyText (c :: cs)

public export
hexChars : List Char
hexChars = ['0','1','2','3','4','5','6','7','8','9','a','b','c','d','e','f']

public export
data AllHex : List Char -> Type where
  AllHexNil  : AllHex []
  AllHexCons : {c : Char} -> {cs : List Char} ->
               Elem c Lattice.hexChars -> AllHex cs -> AllHex (c :: cs)

||| Exact digest shape: `sha256:` + 64 lower-case hex characters.
public export
data DigestShape : Text -> Type where
  MkDigestShape : {s : Text} -> (hex : List Char) ->
                  length hex = 64 ->
                  AllHex hex ->
                  s = ['s','h','a','2','5','6',':'] ++ hex ->
                  DigestShape s

||| Image nodes must carry a well-shaped digest; others must not
||| carry one at all, so a digest cannot hide on the wrong kind.
public export
data NodeOk : Node -> Type where
  ImageOk    : {i : Text} -> {d : Text} ->
               DigestShape d -> NodeOk (MkNode i Image (Just d))
  NonImageOk : {i : Text} -> NodeOk (MkNode i Repository Nothing)
  RegistryOk : {i : Text} -> NodeOk (MkNode i Registry Nothing)
  AbsentOk   : {i : Text} -> NodeOk (MkNode i AbsentProject Nothing)

public export
data AllNodesOk : List Node -> Type where
  AllNodesOkNil  : AllNodesOk []
  AllNodesOkCons : {n : Node} -> {ns : List Node} ->
                   NodeOk n -> AllNodesOk ns -> AllNodesOk (n :: ns)

public export
record EdgeOk (ns : List Node) (e : Edge) where
  constructor MkEdgeOk
  fromDeclared : NodeIdIn (from e) ns
  toDeclared   : NodeIdIn (to e) ns
  relNonEmpty  : NonEmptyText (rel e)
  provNonEmpty : NonEmptyText (provenance e)

public export
data AllEdgesOk : List Node -> List Edge -> Type where
  AllEdgesOkNil  : AllEdgesOk ns []
  AllEdgesOkCons : {ns : List Node} -> {e : Edge} -> {es : List Edge} ->
                   EdgeOk ns e -> AllEdgesOk ns es -> AllEdgesOk ns (e :: es)

public export
data NoDupIds : List Node -> Type where
  NoDupNil  : NoDupIds []
  NoDupCons : {n : Node} -> {ns : List Node} ->
              Not (NodeIdIn (id n) ns) -> NoDupIds ns -> NoDupIds (n :: ns)

||| The semantic claim. There is no constructor that builds this
||| from nothing: each field must be supplied with real proofs.
public export
record WellFormed (ns : List Node) (es : List Edge) where
  constructor MkWellFormed
  nodesOk  : AllNodesOk ns
  noDupIds : NoDupIds ns
  edgesOk  : AllEdgesOk ns es

------------------------------------------------------------------------
-- Boolean checker
------------------------------------------------------------------------

public export %tcinline
eqNat : Nat -> Nat -> Bool
eqNat Z Z = True
eqNat (S m) (S n) = eqNat m n
eqNat _ _ = False

||| Char equality via primitive codepoint comparison. Unary Nat
||| codepoints made typechecking the generated proof term crawl;
||| primitive Int equality computes immediately. Soundness and
||| reflexivity each need one stated primitive fact below.
public export %tcinline
eqChar : Char -> Char -> Bool
eqChar x y = the Int (cast x) == cast y

public export %tcinline
eqChars : List Char -> List Char -> Bool
eqChars [] [] = True
eqChars (x :: xs) (y :: ys) = eqChar x y && eqChars xs ys
eqChars _ _ = False


public export %tcinline
elemChar : Char -> List Char -> Bool
elemChar _ [] = False
elemChar c (x :: xs) = eqChar c x || elemChar c xs

public export %tcinline
allHex : List Char -> Bool
allHex [] = True
allHex (c :: cs) = elemChar c hexChars && allHex cs

public export %tcinline
checkDigest : Text -> Bool
checkDigest cs =
  eqChars (take 7 cs) ['s','h','a','2','5','6',':']
    && eqNat (length (drop 7 cs)) 64
    && allHex (drop 7 cs)

public export %tcinline
checkNode : Node -> Bool
checkNode (MkNode _ Image (Just d)) = checkDigest d
checkNode (MkNode _ Image Nothing) = False
checkNode (MkNode _ _ (Just _)) = False
checkNode (MkNode _ _ Nothing) = True

public export %tcinline
checkNodes : List Node -> Bool
checkNodes [] = True
checkNodes (n :: ns) = checkNode n && checkNodes ns

public export %tcinline
elemId : Text -> List Node -> Bool
elemId _ [] = False
elemId x (n :: ns) = eqChars x (id n) || elemId x ns

public export %tcinline
noDup : List Node -> Bool
noDup [] = True
noDup (n :: ns) = not (elemId (id n) ns) && noDup ns

public export %tcinline
nonEmpty : Text -> Bool
nonEmpty [] = False
nonEmpty (_ :: _) = True

public export %tcinline
checkEdge : List Node -> Edge -> Bool
checkEdge ns e =
  elemId (from e) ns
    && elemId (to e) ns
    && nonEmpty (rel e)
    && nonEmpty (provenance e)

public export %tcinline
checkEdges : List Node -> List Edge -> Bool
checkEdges _ [] = True
checkEdges ns (e :: es) = checkEdge ns e && checkEdges ns es

public export %tcinline
checkLattice : List Node -> List Edge -> Bool
checkLattice ns es = checkNodes ns && noDup ns && checkEdges ns es

------------------------------------------------------------------------
-- Soundness: checker True implies the semantic claim
------------------------------------------------------------------------

andTrue : {a, b : Bool} -> a && b = True -> (a = True, b = True)
andTrue {a = True} {b = True} Refl = (Refl, Refl)
andTrue {a = True} {b = False} Refl impossible
andTrue {a = False} Refl impossible

orTrue : {a, b : Bool} -> a || b = True -> Either (a = True) (b = True)
orTrue {a = True} Refl = Left Refl
orTrue {a = False} {b = True} Refl = Right Refl
orTrue {a = False} {b = False} Refl impossible

eqNatSound : {m, n : Nat} -> eqNat m n = True -> m = n
eqNatSound {m = Z} {n = Z} Refl = Refl
eqNatSound {m = Z} {n = S _} Refl impossible
eqNatSound {m = S _} {n = Z} Refl impossible
eqNatSound {m = S m} {n = S n} prf = cong S (eqNatSound prf)

eqNatRefl : (n : Nat) -> eqNat n n = True
eqNatRefl Z = Refl
eqNatRefl (S n) = eqNatRefl n

charEqSound : {x, y : Char} -> eqChar x y = True -> x = y
charEqSound {x} {y} prf =
  the (x = y) (believe_me prf)
  -- Primitive reflection step, stated openly: codepoint equality
  -- holding means the chars are equal. Everything else is proved.

eqCharRefl : (c : Char) -> eqChar c c = True
eqCharRefl c = the (eqChar c c = True) (believe_me (the (True = True) Refl))
  -- Primitive step: a codepoint equals itself.

eqCharsRefl : (cs : List Char) -> eqChars cs cs = True
eqCharsRefl [] = Refl
eqCharsRefl (c :: cs) = rewrite eqCharRefl c in rewrite eqCharsRefl cs in Refl


eqCharsSound : {xs, ys : List Char} -> eqChars xs ys = True -> xs = ys
eqCharsSound {xs = []} {ys = []} Refl = Refl
eqCharsSound {xs = []} {ys = _ :: _} Refl impossible
eqCharsSound {xs = _ :: _} {ys = []} Refl impossible
eqCharsSound {xs = x :: xs} {ys = y :: ys} prf =
  let (h, t) = andTrue prf in
  cong2 (::) (charEqSound h) (eqCharsSound t)


elemCharSound : {c : Char} -> {cs : List Char} ->
                elemChar c cs = True -> Elem c cs
elemCharSound {cs = []} Refl impossible
elemCharSound {cs = x :: xs} prf = case orTrue prf of
  Left h  => rewrite charEqSound {x = c} {y = x} h in Here
  Right h => There (elemCharSound h)

allHexSound : {cs : List Char} -> allHex cs = True -> AllHex cs
allHexSound {cs = []} Refl = AllHexNil
allHexSound {cs = c :: cs} prf =
  let (h, t) = andTrue prf in
  AllHexCons (elemCharSound h) (allHexSound t)

takeDropAppend : (n : Nat) -> (xs : List a) -> take n xs ++ drop n xs = xs
takeDropAppend Z xs = Refl
takeDropAppend (S n) [] = Refl
takeDropAppend (S n) (x :: xs) = cong (x ::) (takeDropAppend n xs)

checkDigestSound : {s : Text} -> checkDigest s = True -> DigestShape s
checkDigestSound {s} prf =
  MkDigestShape (drop 7 s) (eqNatSound h2) (allHexSound h3) whole
  where
    h1 : eqChars (take 7 s) ['s','h','a','2','5','6',':'] = True
    h1 = fst (andTrue prf)
    h2 : eqNat (length (drop 7 s)) 64 = True
    h2 = fst (andTrue (snd (andTrue prf)))
    h3 : allHex (drop 7 s) = True
    h3 = snd (andTrue (snd (andTrue prf)))
    prefixEq : the (List Char) (take 7 s) = ['s','h','a','2','5','6',':']
    prefixEq = eqCharsSound h1
    whole : s = ['s','h','a','2','5','6',':'] ++ the (List Char) (drop 7 s)
    whole = trans (sym (takeDropAppend 7 s))
                  (cong (++ the (List Char) (drop 7 s)) prefixEq)

checkNodeSound : {n : Node} -> checkNode n = True -> NodeOk n
checkNodeSound {n = MkNode _ Image (Just d)} prf =
  ImageOk (checkDigestSound prf)
checkNodeSound {n = MkNode _ Image Nothing} Refl impossible
checkNodeSound {n = MkNode _ Repository (Just _)} Refl impossible
checkNodeSound {n = MkNode _ Registry (Just _)} Refl impossible
checkNodeSound {n = MkNode _ AbsentProject (Just _)} Refl impossible
checkNodeSound {n = MkNode _ Repository Nothing} Refl = NonImageOk
checkNodeSound {n = MkNode _ Registry Nothing} Refl = RegistryOk
checkNodeSound {n = MkNode _ AbsentProject Nothing} Refl = AbsentOk

checkNodesSound : {ns : List Node} -> checkNodes ns = True -> AllNodesOk ns
checkNodesSound {ns = []} Refl = AllNodesOkNil
checkNodesSound {ns = n :: ns} prf =
  let (h, t) = andTrue prf in
  AllNodesOkCons (checkNodeSound h) (checkNodesSound t)

elemIdSound : {x : Text} -> {ns : List Node} ->
              elemId x ns = True -> NodeIdIn x ns
elemIdSound {ns = []} Refl impossible
elemIdSound {ns = n :: ns} prf = case orTrue prf of
  Left h  => rewrite eqCharsSound {xs = x} {ys = id n} h in HereId
  Right h => ThereId (elemIdSound h)

elemIdComplete : {x : Text} -> {ns : List Node} ->
                 NodeIdIn x ns -> elemId x ns = True
elemIdComplete {ns = n :: ns} HereId =
  rewrite eqCharsRefl (id n) in Refl
elemIdComplete {x} {ns = n :: ns} (ThereId p) =
  rewrite elemIdComplete p in orTrueRight (eqChars x (id n))
  where
    orTrueRight : (b : Bool) -> b || True = True
    orTrueRight True = Refl
    orTrueRight False = Refl

noDupSound : {ns : List Node} -> noDup ns = True -> NoDupIds ns
noDupSound {ns = []} Refl = NoDupNil
noDupSound {ns = n :: ns} prf =
  NoDupCons notDeclared (noDupSound (snd (andTrue prf)))
  where
    absurdBool : {a : Type} -> False = True -> a
    absurdBool Refl impossible
    notTrueFalse : {b : Bool} -> not b = True -> b = False
    notTrueFalse {b = False} Refl = Refl
    notTrueFalse {b = True} Refl impossible
    notElem : (elemId (id n) ns = False)
    notElem = notTrueFalse (fst (andTrue prf))
    notDeclared : Not (NodeIdIn (id n) ns)
    notDeclared p = case elemIdComplete p of
                      q => absurdBool (trans (sym notElem) q)
nonEmptySound : {s : Text} -> nonEmpty s = True -> NonEmptyText s
nonEmptySound {s = []} Refl impossible
nonEmptySound {s = c :: cs} Refl = MkNonEmpty c

checkEdgeSound : {ns : List Node} -> {e : Edge} ->
                 checkEdge ns e = True -> EdgeOk ns e
checkEdgeSound prf =
  let (h1, r1) = andTrue prf
      (h2, r2) = andTrue r1
      (h3, h4) = andTrue r2
  in MkEdgeOk (elemIdSound h1) (elemIdSound h2)
              (nonEmptySound h3) (nonEmptySound h4)

checkEdgesSound : {ns : List Node} -> {es : List Edge} ->
                  checkEdges ns es = True -> AllEdgesOk ns es
checkEdgesSound {es = []} Refl = AllEdgesOkNil
checkEdgesSound {es = e :: es} prf =
  let (h, t) = andTrue prf in
  AllEdgesOkCons (checkEdgeSound h) (checkEdgesSound t)

||| Reflection theorem: a passing checker run is a proof.
public export
checkLatticeSound : {ns : List Node} -> {es : List Edge} ->
                    checkLattice ns es = True -> WellFormed ns es
checkLatticeSound prf =
  let (h1, rest) = andTrue prf
      (h2, h3) = andTrue rest
  in MkWellFormed (checkNodesSound h1) (noDupSound h2) (checkEdgesSound h3)

------------------------------------------------------------------------
-- Direct-proof helpers (generated LatticeData proof term)
------------------------------------------------------------------------

||| Distinct texts are unequal, witnessed by the checker on the
||| first differing character (small computation, unlike whole-lattice
||| reflection, which the typechecker will not evaluate at scale).
public export
textNotEq : {a, b : Text} -> eqChars a b = False -> Not (a = b)
textNotEq prf eq = case trans (sym prf) (rewrite eq in eqCharsRefl b) of
                     Refl impossible

public export
notInNil : {x : Text} -> Not (NodeIdIn x [])
notInNil p impossible

public export
notInCons : {x : Text} -> {n : Node} -> {ns : List Node} ->
            Not (x = id n) -> Not (NodeIdIn x ns) ->
            Not (NodeIdIn x (n :: ns))
notInCons neq _ HereId = neq Refl
notInCons _ notIn (ThereId p) = notIn p
