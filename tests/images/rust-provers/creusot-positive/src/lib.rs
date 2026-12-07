// SPDX-License-Identifier: MPL-2.0
// Positive control: the contract is true, so Creusot + Why3find must prove it.
use creusot_std::prelude::*;

#[requires(a@ < i64::MAX@)]
#[ensures(result@ == a@ + 1)]
pub fn add_one(a: i64) -> i64 {
    a + 1
}
