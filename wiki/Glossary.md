<!-- berrywiki
id: 3f2f5fc5-dc92-4ef9-83c2-7b29d75e6f93
parent: 2844cd7f-088f-468c-b0d5-05fc0119852a
position: 5
kind: page
tags:
  - glossary
archived: false
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# Glossary

- **Candidate** — a build recipe and controls exist; no public digest
  confirmed. (README wording overtaken 24/12/2026: 13/13 pullable.)
- **Checker environment** — the pinned image a receipt names; fixing it
  is what this repository does.
- **Control** — a positive example the checker must accept and a
  negative it must reject with its own diagnostic.
- **Cubical mode vs library** — mode is a flag in the Agda binary;
  the library (`Cubical.*`) is separate code, not installed here.
- **Detached package** — a GHCR package no longer connected to the
  repository that published it (here: after the org transfer).
- **Digest pinning** — referencing `name@sha256:<digest>`, immutable,
  never a floating tag.
- **Pearlite** — Creusot's contract language for Rust.
- **PWG-1** — strongest Proof Witness Grade class; `pwg1-receipt`
  checks receipt fields, Mathesis derives the grade.
- **Receipt** — the consumer's record tying a result to a source
  commit and checker digest. This repository stores none.
- **Reattach** — fixing publish gates to the new org, republishing,
  setting visibility, reconnecting packages to the repository.
