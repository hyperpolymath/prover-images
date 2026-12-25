<!-- berrywiki
id: fdf93630-2e7e-40da-bd42-64f8d47f4951
parent: 2844cd7f-088f-468c-b0d5-05fc0119852a
position: 4
kind: page
tags:
  - theorists
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# prover-images for theorists

**Status, 24/12/2026:** the repository is `stuff-of-awe/prover-images`
(main `8af81ae`). All 13/13 images are anonymously pullable today, but
under the detached old namespace `ghcr.io/hyperpolymath/prover-images/*`,
tag `sha-6b569620ad668e785b59d96f6611f52c351ca63a` (plus attestation
tags). 0/13 exist under `stuff-of-awe`; the publish gates still hardcode
the old name, so republishing is blocked until they are fixed. Pin by
digest, never by tag. `README.adoc`, `docs/REGISTRY.adoc` and
`docs/PROVER-IMAGES.adoc` are canonical; where this wiki disagrees with
them, they win until fixed — except the registry's 3-digest table
(checked 18/12/2026), which the 24/12/2026 audit superseded: 13/13
pullable, 10 digests not yet recorded in the docs.

## What an image establishes

These images are not provers and hold no proofs or receipts. They fix
the *checker environment* a receipt names, so a result can be tied to an
image digest. A digest proves which checker ran; it does not prove the
checker correct, the statement faithful, or the build equal to any
formal model.

- Candle: the upstream soundness theorem concerns theorems exported via
  the kernel channel; image tests exercise that channel and an invalid
  inference. No binary-correspondence proof is claimed.
- Metamath is a foundation-diverse independent witness; supply your own
  proof database. `pwg1-receipt` validates receipt fields only — it
  runs no proofs and awards no grade; Mathesis and the canon reader
  derive grades from evidence.
- Creusot and Verus on one function are not two independent witnesses.
  Fixture crates (`add_one`-style) test that checkers accept a true
  claim and reject a false one, nothing about estate code.
- Aeneas/Charon translation alone establishes no theorem about the
  source Rust. Idris 2 controls cover type checking only; ABI
  correspondence remains a consumer obligation.
- Foundational stance is per image and currently narrow: Agda cubical
  mode without the cubical library is not a cubical universe you can
  import; Lean/Rocq without Mathlib/MathComp are core/stdlib checkers.
  Alternatives (Arend, Rzk, cooltt, Lambdapi, Isabelle, SMT pair) are
  proposals, not images — see the programme alternatives note, and do
  not cite them as available.
