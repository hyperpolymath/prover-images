#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
#
# test-prover-images.sh — run a positive and a negative proof inside each built
# prover image, so a green image is shown to ACCEPT a true statement and to
# REJECT a false one (a checker that accepts everything would pass the first
# alone). Fail-closed: a missing image, a rejected positive, an accepted
# negative, or a negative that fails for a reason other than the checker
# rejecting the claim, is a FAIL.
#
# Usage: test-prover-images.sh [IMAGE ...] (default: all managed images)
#        rocq and rust-provers also check docker/podman/nerdctl client
#        versions (client-only; no daemon or socket required), and
#        rust-provers checks cargo --version.
# Env:   ENGINE  container engine (podman, docker, or nerdctl), default podman
#        TAG     image tag, default candidate; image is prover-images/<name>:$TAG
#        RUN_ARGS extra engine run args (e.g. a proxy for a sandbox); optional
# Exit:  0 all controls behave; 1 a control misbehaved; 2 usage / no engine.
#
# Network: every control runs with --network=none EXCEPT the Creusot ones in
# rust-provers. Their fixture crates depend on `creusot-std = "=0.16.0"`,
# which cargo downloads from crates.io, so those two controls need network
# (and a proxy / CA, if the host needs one, through RUN_ARGS). The Verus
# controls and the agda and lean controls are offline.
#
# Bash 3 compatible (no associative arrays, no case conversion).
set -euo pipefail

ENGINE="${ENGINE:-podman}"
TAG="${TAG:-candidate}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v "$ENGINE" >/dev/null 2>&1 || { echo "error: no container engine '$ENGINE'" >&2; exit 2; }

images=("$@"); [ "${#images[@]}" -gt 0 ] || images=(agda lean rocq candle metamath pwg1-receipt idris2 spark ats2 rust-provers aeneas creusot verus)
fail=0

# Podman calls this `image exists`; Docker and nerdctl expose `image inspect`.
# Keep the check engine-aware so a successfully loaded Docker image is not
# mistaken for a missing image before any proof control can run.
image_exists() {
    case "${ENGINE##*/}" in
        podman) "$ENGINE" image exists "$1" >/dev/null 2>&1 ;;
        docker|nerdctl) "$ENGINE" image inspect "$1" >/dev/null 2>&1 ;;
        *) "$ENGINE" image inspect "$1" >/dev/null 2>&1 || "$ENGINE" image exists "$1" >/dev/null 2>&1 ;;
    esac
}

# controls_for IMAGE → one control per line:
#   label|fixture dir under tests/images/IMAGE|net|command run in /w|rejection regex
# net is "none" (offline) or "net" (network allowed). The first control of a
# pair is the positive (must exit 0); the second the negative (must exit
# non-zero AND print the regex, so a crash or a missing file cannot pass as
# "rejected").
controls_for() {
    case "$1" in
        agda)
            echo "positive|.|none|agda --safe Positive.agda|"
            echo "negative|.|none|agda --safe Negative.agda|refl !=|!= .*of type|Cannot " ;;
        lean)
            echo "positive|.|none|lean Positive.lean|"
            echo "negative|.|none|lean Negative.lean|[Tt]ype mismatch|The rfl tactic|not definitionally equal|Not a definitional equality" ;;
        rocq)
            echo "positive|.|none|rocq compile Positive.v|"
            echo "negative|.|none|rocq compile Negative.v|Unable to unify|Cannot " ;;
        candle)
            echo "positive|.|none|bash control.sh Positive|"
            echo "negative|.|none|bash control.sh Negative|^Candle rejected invalid TRANS" ;;
        metamath)
            echo "positive|.|none|check-mm Positive.mm|"
            echo "negative|.|none|check-mm Negative.mm|does not match the statement being proved" ;;
        pwg1-receipt)
            echo "positive|.|none|check-pwg1-receipt positive.receipt|"
            echo "floating tag negative|.|none|check-pwg1-receipt negative-floating-tag.receipt|FAIL rocq image not digest-pinned"
            echo "duplicate negative|.|none|cat positive.receipt positive.receipt > duplicate && check-pwg1-receipt duplicate|FAIL commit not a 40-hex SHA" ;;
        idris2)
            echo "positive|.|none|idris2 --check Positive.idr|"
            echo "negative|.|none|idris2 --check Negative.idr|Mismatch between|Can't solve constraint|[Cc]an't unify" ;;
        ats2)
            echo "positive|.|none|patsopt --typecheck -s Interface.sats && patsopt --typecheck -d Positive.dats|"
            echo "negative|.|none|patsopt --typecheck -d Negative.dats|linear dynamic variable .* needs to be consumed" ;;
        spark)
            local prove="gnatprove -P check.gpr --mode=prove --report=all --checks-as-errors=on --prover=z3 -j1"
            echo "positive|positive|none|$prove > proof.log 2>&1 && grep -F 'assertion proved' proof.log|"
            echo "negative|negative|none|$prove|assertion might fail" ;;
        creusot|rust-provers)
            echo "creusot positive|creusot-positive|net|cargo creusot|"
            echo "creusot negative|creusot-negative|net|cargo creusot|[Uu]nproved|[Pp]roof failed|[Ff]ailed to prove|✘"
            [ "$1" = rust-provers ] || return 0
            controls_for verus
            echo "kani positive|.|none|kani kani-positive.rs|"
            echo "kani negative|.|none|kani kani-negative.rs|VERIFICATION:- FAILED|assertion failed"
            echo "prusti positive|.|none|prusti-rustc --crate-type=lib prusti-positive.rs|"
            echo "prusti negative|.|none|prusti-rustc --crate-type=lib prusti-negative.rs|[Vv]erification error|overflow" ;;
        verus)
            echo "verus positive|verus-positive|none|verus positive.rs|"
            echo "verus negative|verus-negative|none|verus negative.rs|postcondition not satisfied" ;;
        aeneas)
            echo "aeneas positive|positive|none|charon cargo --preset=aeneas && aeneas -backend lean aeneas_positive.llbc && grep -R add_one . --include=*.lean|"
            printf '%s\n' "aeneas negative|negative|none|charon cargo --preset=aeneas && aeneas -backend lean aeneas_negative.llbc && grep -R add_one . --include=*.lean && printf 'theorem false_claim : (1:Nat) = 2 := rfl\n' > FalseClaim.lean && lean FalseClaim.lean|[Tt]ype mismatch|not definitionally equal" ;;
        *) echo "error: unknown image '$1'" >&2; exit 2 ;;
    esac
}


# Client/tool conformance: versions only, no daemon, socket or network.
# A missing client is a FAIL, so "available when needed" is checked, not hoped.
check_tools() {
    case "$1" in
        rocq|rust-provers)
            for spec in "docker --version|26.1.5" "podman --version|5.4.2" "nerdctl --version|2.4.3"; do
                cmd="${spec%%|*}"; want="${spec#*|}"
                if out="$("$ENGINE" run --rm --network=none "$img" bash -c "$cmd" 2>&1)" && printf '%s' "$out" | grep -Fq "$want"; then
                    echo "PASS  $name client: $out"
                else
                    echo "FAIL  $name client '$cmd' (wanted $want): $out"; fail=1
                fi
            done ;;
    esac
    case "$1" in
        rust-provers)
            if out="$("$ENGINE" run --rm --network=none "$img" bash -c "cargo --version && cargo kani --version && test -x /opt/prusti/prusti-rustc && java -version" 2>&1)"; then
                echo "PASS  $name tool: $out"
            else
                echo "FAIL  $name cargo --version: $out"; fail=1
            fi ;;
        rocq)
            if out="$("$ENGINE" run --rm --network=none "$img" bash -c "rocq --version" 2>&1)" && printf '%s' "$out" | grep -Fq "9.3.0"; then
                echo "PASS  $name tool: $out"
            else
                echo "FAIL  $name rocq --version: $out"; fail=1
            fi ;;
    esac
}

for name in "${images[@]}"; do
    img="prover-images/${name}:${TAG}"
    dir="$here/tests/images/$name"
    case "$name" in
        pwg1-receipt) dir="$here/tests/pwg1" ;;
        creusot|verus) dir="$here/tests/images/rust-provers" ;;
    esac
    if ! image_exists "$img"; then
        echo "FAIL  $name: image $img not built"; fail=1; continue
    fi
    echo "== $name ($img) =="
    title=$("$ENGINE" image inspect --format '{{index .Config.Labels "org.opencontainers.image.title"}}' "$img")
    if [ "$title" != "prover-images/$name" ]; then
        echo "FAIL  $name: unexpected OCI title '$title'"; fail=1; continue
    fi
    if [ "$("$ENGINE" run --rm --network=none "$img" id -u)" != 1001 ]; then
        echo "FAIL  $name: expected default UID 1001"; fail=1; continue
    fi
    check_tools "$name"
    controls="$(controls_for "$name")" || exit 2
    while IFS= read -r line; do
        # The regex may itself contain '|', so split off only the first four fields.
        label="${line%%|*}"; rest="${line#*|}"
        sub="${rest%%|*}"; rest="${rest#*|}"
        net="${rest%%|*}"; rest="${rest#*|}"
        cmd="${rest%%|*}"; re="${rest#*|}"; [ "$re" = "$rest" ] && re=""
        positive=0; case "$label" in *positive) positive=1 ;; esac

        # Fixtures are copied to a throwaway writable directory: the image runs
        # as uid 1001, not root, and checkers write next to the source (.agdai,
        # target/, verif/).
        work="$(mktemp -d)"; cp -R "$dir/$sub"/. "$work"/; chmod -R a+rwX "$work"
        # A --network in RUN_ARGS (e.g. --network=host to reach a proxy) replaces
        # the per-control choice; say so, because "offline" then no longer holds.
        netargs=(); [ "$net" = "none" ] && netargs=(--network=none)
        case "${RUN_ARGS:-}" in *--network*) netargs=(); echo "NOTE  RUN_ARGS sets --network: controls are NOT offline" ;; esac
        # Map rootless Podman output back to the invoking user for cleanup.
        if [ "${ENGINE##*/}" = podman ] && [ "$(id -u)" != 0 ]; then
            netargs+=("--userns=keep-id:uid=1001,gid=1001")
        fi
        # shellcheck disable=SC2086
        run() { "$ENGINE" run --rm ${netargs[@]+"${netargs[@]}"} ${RUN_ARGS:-} -v "$work:/w" -w /w "$img" bash -c "$1"; }

        if [ "$positive" -eq 1 ]; then
            if out="$(run "$cmd" 2>&1)"; then
                echo "PASS  $name $label accepted"; printf '%s\n' "$out" | sed 's/^/      /'
            else
                echo "FAIL  $name $label was rejected"; printf '%s\n' "$out" | sed 's/^/      /'; fail=1
            fi
        else
            if out="$(run "$cmd" 2>&1)"; then
                echo "FAIL  $name $label was ACCEPTED (the checker accepts a false claim)"
                printf '%s\n' "$out" | sed 's/^/      /'; fail=1
            elif [ "$?" -lt 125 ] && [ -n "$re" ] && grep -E -q "$re" <<<"$out"; then
                echo "PASS  $name $label rejected by the checker"; printf '%s\n' "$out" | sed 's/^/      /'
            else
                echo "FAIL  $name $label failed, but not with a checker rejection"
                printf '%s\n' "$out" | sed 's/^/      /'; fail=1
            fi
        fi
        rm -rf "$work"
    done <<<"$controls"
done
[ "$fail" -eq 0 ] && echo "ALL CONTROLS BEHAVE" || echo "CONTROL FAILURE"
exit "$fail"
