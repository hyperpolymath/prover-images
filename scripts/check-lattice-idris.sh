#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
# Typecheck the lattice schema + generated data, and confirm the
# dangling-edge mutant is rejected. Uses $IDRIS2, else idris2 on PATH.
# Pinned checker image:
#   ghcr.io/hyperpolymath/prover-images/idris2@sha256:42259900e0bd4e023073e4c10a5d6b64a6dee7d676fe842760dc4c5117bdbfdc
set -eu
IDRIS2="${IDRIS2:-idris2}"
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
"$IDRIS2" --source-dir "$root/lattice/idris2" --build-dir "$build" \
  --check "$root/lattice/idris2/LatticeData.idr"
if "$IDRIS2" --source-dir "$root/lattice/idris2" --build-dir "$build" \
     --check "$root/lattice/idris2/Mutants/MutantDanglingEdge.idr" \
     >/dev/null 2>&1; then
  echo "MUTANT COMPILED: WellFormed is vacuous" >&2
  exit 1
fi
echo "lattice Idris2 check passed; dangling-edge mutant rejected"
