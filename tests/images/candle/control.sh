#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
# REPL errors do not set the process exit status. Check the kernel export
# for reflexivity and the specific caught TRANS failure for the other case.
set -eu
candle < "$1.ml" > transcript 2>&1 || { tail -20 transcript; exit 2; }
tail -18 transcript
printf '\n'
if grep -Eq 'ERROR:|EXCEPTION:' transcript; then exit 2; fi
case "$1" in
    Positive)
        grep -q '^[(]Sequent ()' transcript &&
            test "$(grep -Fc '(Var x (Tyvar A))' transcript)" = 2 ;;
    Negative)
        if grep -q 'val rejected = True: bool' transcript && ! grep -q '^[(]Sequent ' transcript; then
            echo 'Candle rejected invalid TRANS'
            exit 1
        fi
        exit 0 ;;
    *) exit 2 ;;
esac
