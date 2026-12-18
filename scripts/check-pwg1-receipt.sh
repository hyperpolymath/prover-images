#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
#
# check-pwg1-receipt.sh — the PWG-1 meta-checker for prover-images.
#
# PWG-1 (PROOF-POLICY §8, standards; Mathesis derives grades from home-repo
# receipts and does not assert them) is the strongest Proof Witness Grade:
# PWG-2ii (Agda proof plus Rocq and Lean recheck legs, both RECONCILED)
# PLUS every counted witness has a current receipt from a headless,
# isolated, digest-pinned checker run on the exact source commit.
#
# This script checks the structural part of that class-one condition on the
# image side: it fail-closed verifies a receipt names all three witnesses,
# each with a digest-pinned image (NAME[:TAG]@sha256:<64 hex>, never a
# floating tag), the same source commit, and RECONCILED legs. It does not
# assign a grade by hand and does not replace the canon receipt reader in
# standards / the Mathesis claims registry, which derive the grade.
#
# Receipt format (one key=value per line):
#   commit=<40-hex source commit>
#   agda.image=ghcr.io/hyperpolymath/prover-images/agda@sha256:<64 hex>
#   agda.commit=<same commit>
#   rocq.image=...  rocq.commit=...  rocq.leg=RECONCILED
#   lean.image=...  lean.commit=...  lean.leg=RECONCILED
# Usage: check-pwg1-receipt.sh RECEIPT
# Exit: 0 PWG-1 image/receipt conditions met; 1 not met; 2 usage.
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 RECEIPT" >&2; exit 2; }
receipt="$1"; [ -f "$receipt" ] || { echo "FAIL no receipt $receipt" >&2; exit 1; }
# Match keys literally. Missing or duplicated evidence is ambiguous.
get() {
  awk -F= -v key="$1" '$1 == key {n++; value=substr($0, length(key)+2)}
    END {if (n == 1) print value}' < "$receipt"
}
fail=0
commit="$(get commit)"
printf '%s' "$commit" | grep -Eq '^[0-9a-f]{40}$' || { echo "FAIL commit not a 40-hex SHA: '$commit'"; fail=1; }
for w in agda rocq lean; do
  image="$(get "$w.image")"; wcommit="$(get "$w.commit")"
  if printf '%s' "$image" | grep -Eq "^ghcr\\.io/hyperpolymath/prover-images/$w(:[A-Za-z0-9._-]+)?@sha256:[0-9a-f]{64}$"; then
    echo "PASS $w image digest-pinned: $image"
  else
    echo "FAIL $w image not digest-pinned prover-images/$w: '$image'"; fail=1
  fi
  [ "$wcommit" = "$commit" ] && [ -n "$commit" ] || { echo "FAIL $w commit '$wcommit' != receipt commit '$commit'"; fail=1; }
done
for w in rocq lean; do
  leg="$(get "$w.leg")"
  [ "$leg" = "RECONCILED" ] || { echo "FAIL $w leg not RECONCILED: '$leg'"; fail=1; }
done
[ "$fail" -eq 0 ] && echo "PWG-1 receipt conditions met (grade itself is derived by the canon reader/Mathesis, not asserted here)" || echo "PWG-1 receipt conditions NOT met"
exit "$fail"
