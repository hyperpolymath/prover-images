<!-- berrywiki
id: 634d92a7-e566-41df-afe4-a945ff01a61f
parent: 2844cd7f-088f-468c-b0d5-05fc0119852a
position: 2
kind: page
tags:
  - maintainers
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# prover-images for maintainers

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

## First job: reattach publishing

The publish gates hardcode `hyperpolymath/prover-images` while the image
name is now dynamic to `stuff-of-awe`, so a publish run cannot succeed
as-is. Decide deliberately: fix gates + republish 13/13 under
`stuff-of-awe` + set public + connect the repository, **or** keep the
`hyperpolymath` namespace as a stated decision. Either way, then update
`docs/REGISTRY.adoc` and `README.adoc` to 13/13 with current digests
(today: 3 historical digests, 18/12/2026, attestation unverified) and
add the machine-readable index JSON (name, digest, version, entrypoint,
licence, size, stance) — with no `latest`, the index is the only sane
door for AI consumers.

## Standing rules

- One Containerfile per image in `build/container/<name>/`; every `FROM`
  by digest; every download SHA-256 or commit checked; Podman preferred;
  non-root `prover` (UID 1001).
- Publishing only from a push to `main`; pull requests build and run
  controls without registry credentials. Attestation is requested after
  the published digest is checked; the 3 historical digests have no
  verified attestation. No cosign, no SBOM step, no vulnerability-scan
  gate evidenced yet.
- Not pinned by hash: apt layer (live Debian trixie), opam index, rustup
  channel manifests. Rebuilds are not byte-for-byte reproducible; digest
  pinning gives an immutable deployed image, not a reproducible build.
- Consumer verification is thin: only `rust-provers` has a
  consumer-container job; the other 12 are not consumer-verified.
- Stale references to sweep on reattach: README badges/Pages/Scorecard,
  OCI source labels, and docs naming `hyperpolymath` (27 files matched
  `hyperpolymath/prover-images` on 24/12/2026).
