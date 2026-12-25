<!-- berrywiki
id: 89329ce3-a093-436e-bc1b-3041fea51f19
parent: 2844cd7f-088f-468c-b0d5-05fc0119852a
position: 1
kind: page
tags:
  - users
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# prover-images for users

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

## The 13 images

`candle`, `metamath`, `pwg1-receipt`, `spark`, `idris2`, `ats2`, `lean`,
`agda`, `rocq`, `rust-provers` (Creusot+Pearlite, Verus, Kani 0.68,
Prusti 2023 pin), `aeneas` (+Charon), `creusot`, `verus` — all under
`ghcr.io/hyperpolymath/prover-images/<name>`. Versions and limits:
`docs/PROVER-IMAGES.adoc`. Kani/Prusti exist only inside `rust-provers`;
Charon only inside `aeneas`.

## Pull and pin

```bash
docker pull ghcr.io/hyperpolymath/prover-images/<image>@sha256:<64-hex-digest>
```

Podman and nerdctl work the same way. Record the digest in your receipt;
a floating tag would silently change the checker under it. There is no
`latest` by design (sha tags only; version tags only on `creusot`
`v0.16.0` and `verus` `release-0.2026.12.13.c2ee748`). Until the
machine-readable index lands, get a digest by pulling the sha tag once
and reading the `Digest:` line.

## Know before you rely on one

- x86_64 Linux (`linux/amd64`) only; no arm64 claim. Runs as `prover`,
  UID 1001. You still need a local Docker/Podman/nerdctl host: the
  container removes installation, not runtime. No MCP server, hosted
  API or consumer workflow exists yet.
- Entrypoints differ per image (some default to a shell, some to
  `--version`); there is no uniform command manifest yet. Check
  `build/container/<name>/Containerfile` for the binary name.
- Agda 2.6.4.3 has cubical *mode* in the binary; the cubical *library*
  (`Cubical.*`) and stdlib are not installed. Lean is core only, no
  Mathlib. Rocq and Idris 2 are stdlib only.
- Creusot controls need crates.io network access; not offline.
- Not here at all: Atoma, Chancel/Canonry, Bactrian, Quintessence,
  Apodeixis.jl (estate provers, no recipes yet).
