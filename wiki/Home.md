<!-- berrywiki
id: 2844cd7f-088f-468c-b0d5-05fc0119852a
parent: null
position: 0
kind: page
tags:
  - index
  - overview
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# prover-images — Wiki Home

Pinned OCI container images of proof checkers — Agda, Rocq, Lean, Idris 2,
ATS2, SPARK/GNATprove, Candle, Metamath, Creusot, Verus, Aeneas/Charon and
a combined Rust bundle — so a proof receipt can name the exact checker
environment that checked it, by digest.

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

| Section | Read it if you want to… |
|---|---|
| [[For-Users]] | pull an image and check a proof |
| [[For-Maintainers]] | build, publish, pin and keep the registry honest |
| [[For-Developers]] | change a Containerfile, add a prover, run controls |
| [[For-Theorists]] | know what an image does and does not establish |

Every section also uses [[Glossary]] and [[Status-And-Open-Items]].

## About this wiki

A BerryWiki notebook: plain Markdown in `wiki/`, each page with a hidden
metadata block (id, parent, position, tags). Readable without BerryWiki;
this folder is the source of truth, any forge wiki is a mirror, never
hand-edited. Prose CC-BY-SA-4.0; code MPL-2.0. It supersedes the four
stubs in `docs/wikis/staged/` (12–18 lines each, status dated 16/12/2026).
