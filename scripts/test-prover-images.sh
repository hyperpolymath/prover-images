#!/usr/bin/env bash
#
# test-prover-images.sh — run a positive and a negative proof inside each built
# prover image, so a green image is shown to ACCEPT a true statement and to
# REJECT a false one (a checker that accepts everything would pass the first
# alone). Fail-closed: a missing image, a rejected positive, an accepted
# negative, or a negative that fails for a reason other than the checker
# rejecting the claim, is a FAIL.
#
# Usage: test-prover-images.sh [agda|lean|creusot|verus ...]   (default: agda lean creusot verus)
# Env:   ENGINE  container engine, default podman (Podman, not Docker)
#        TAG     image tag, default candidate; image is prover-images/<name>:$TAG
#        RUN_ARGS extra engine run args (e.g. a proxy for a sandbox); optional
# Exit:  0 all controls behave; 1 a control misbehaved; 2 usage / no engine.
set -euo pipefail

ENGINE="${ENGINE:-podman}"   # CI sets ENGINE=docker
TAG="${TAG:-candidate}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v "$ENGINE" >/dev/null 2>&1 || { echo "error: no container engine '$ENGINE'" >&2; exit 2; }

images=("$@"); [ "${#images[@]}" -gt 0 ] || images=(agda lean creusot verus)
fail=0

# checker NAME FILE → the command run in /w inside the image
cmd_for() {
    case "$1" in
        agda) echo "agda --safe $2" ;;
        lean) echo "lean $2" ;;
        creusot) echo "rm -rf proj && cargo creusot new proj >/dev/null && cp $2 proj/src/lib.rs && cd proj && CARGO_NET_OFFLINE=true cargo creusot" ;;
        verus) echo "cp $2 t.rs && verus t.rs" ;;
        *) echo "error: unknown image '$1'" >&2; exit 2 ;;
    esac
}

# expected diagnostic of the REJECTION (so a crash or missing file cannot pass as "rejected")
reject_re_for() {
    case "$1" in
        agda) echo 'refl !=|!= .*of type|Cannot ' ;;
        lean) echo 'type mismatch|The rfl tactic|not definitionally equal|error' ;;
        creusot) echo "nproved|ailed|[Uu]nknown|[Tt]imeout|not proved" ;;
        verus) echo "verification results:: .*[1-9][0-9]* errors|postcondition not satisfied" ;;
    esac
}

for name in "${images[@]}"; do
    img="prover-images/${name}:${TAG}"
    dir="$here/tests/images/$name"
    ext="$name"
    "$ENGINE" image inspect "$img" >/dev/null 2>&1 || { echo "FAIL  $name: image $img not built"; fail=1; continue; }
    echo "== $name ($img) =="
    # shellcheck disable=SC2086
    # Agda writes .agdai next to the source, so the fixtures are copied to a
    # throwaway writable directory (the image runs as uid 1001, not root).
    work="$(mktemp -d)"; cp "$dir"/* "$work"/; chmod -R a+rwX "$work"
    run() { "$ENGINE" run --rm --network=none ${RUN_ARGS:-} -v "$work:/w" -w /w "$img" bash -c "$1"; }

    if out="$(run "$(cmd_for "$name" "Positive.$ext")" 2>&1)"; then
        echo "PASS  $name positive accepted"; printf '%s\n' "$out" | sed 's/^/      /'
    else
        echo "FAIL  $name positive was rejected"; printf '%s\n' "$out" | sed 's/^/      /'; fail=1
    fi

    if out="$(run "$(cmd_for "$name" "Negative.$ext")" 2>&1)"; then
        echo "FAIL  $name negative was ACCEPTED (the checker accepts a false claim)"
        printf '%s\n' "$out" | sed 's/^/      /'; fail=1
    elif grep -E -q "$(reject_re_for "$name")" <<<"$out"; then
        echo "PASS  $name negative rejected by the checker"; printf '%s\n' "$out" | sed 's/^/      /'
    else
        echo "FAIL  $name negative failed, but not with a checker rejection"
        printf '%s\n' "$out" | sed 's/^/      /'; fail=1
    fi
    rm -rf "$work"
done
[ "$fail" -eq 0 ] && echo "ALL CONTROLS BEHAVE" || echo "CONTROL FAILURE"
exit "$fail"
