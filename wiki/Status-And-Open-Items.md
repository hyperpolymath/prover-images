<!-- berrywiki
id: 5c423e67-9e9b-4d1f-b05e-280fd63663a7
parent: 2844cd7f-088f-468c-b0d5-05fc0119852a
position: 6
kind: page
tags:
  - status
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# Status and open items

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

## Open, ordered

1. Publish/reattach decision and fix (gates hardcode old org; 0/13
   under `stuff-of-awe`).
2. Registry/README to 13/13 digests; machine-readable index JSON.
3. Remote execution door: none exists (no MCP, API, or reusable
   consumer workflow among 41 workflow files). Proposal: multi-prover
   MCP over this image set with consent boundary and axiom audit.
4. Agda cubical library + stdlib, or plainer labelling; Lean Mathlib,
   Rocq MathComp decisions.
5. arm64 decision (currently amd64 only).
6. Uniform entrypoint/manifest and per-image usage examples.
7. Provenance: cosign/SBOM/vulnerability scan; upstream checker
   licences in OCI labels (today MPL-2.0 only).
8. Consumer verification for the 12 images without it; per-image
   size table (only `rust-provers` 4.35 GB documented).
9. Estate provers absent: Atoma, Chancel/Canonry, Bactrian,
   Quintessence, Apodeixis.jl.

## Set up well

Anonymous pull 13/13, digest-pinning doctrine, positive/negative
controls per image, non-root UID 1001, pinned bases/checksums,
attestation in the publish workflow.
