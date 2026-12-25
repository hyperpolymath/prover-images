<!-- berrywiki
id: 26bdb0b5-e53b-4b3b-b63f-61125628514d
parent: 2844cd7f-088f-468c-b0d5-05fc0119852a
position: 3
kind: page
tags:
  - developers
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# prover-images for developers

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

## Controls

```bash
bash scripts/test-prover-images.sh <image>   # locally built candidate
ENGINE=docker bash scripts/test-prover-images.sh <image>  # or nerdctl
```

Default engine Podman. Controls check UID 1001, a positive example
accepted, and a negative rejected with the checker's own diagnostic —
any other failure is a FAIL. Fixtures in `tests/images/<name>/`;
receipt fixtures in `tests/pwg1/`. Creusot fixtures need crates.io
(`creusot-std = "=0.15.0"`); set `RUN_ARGS` for a proxy. Verus controls
run with `--network=none`.

## Layout lessons already paid for

- `rust-provers`: toolchains in `/opt/rust`, Creusot data in
  `/opt/creusot`, Verus in `/opt/verus`, found via environment variables
  (`RUSTUP_HOME`, `CARGO_HOME`, `CREUSOT_DATA_HOME`, `XDG_CONFIG_HOME`),
  not `$HOME` — a GitHub job `container:` sets `HOME=/github/home`.
- `chmod` inside the layer that creates the files: a later layer copies
  every file again (once 8.43 GB instead of 4.35 GB).
- Docker/Podman/nerdctl *clients* ship in `rocq` and `rust-provers`.
  Client availability is not daemon access: never mount a host socket
  merely because the client exists; socket access is host-root
  equivalent. Prefer rootless Podman, no socket at all.
- Adding a prover: Containerfile + positive/negative controls + pin
  table row in `docs/PROVER-IMAGES.adoc` + registry/index entry. A build
  alone does not establish publication.
