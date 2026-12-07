// SPDX-License-Identifier: MPL-2.0
// Negative control: the contract is FALSE (the body adds 1, the contract says
// 2), so the proof must fail with an unproved goal.
use creusot_std::prelude::*;

#[requires(a@ < i64::MAX@)]
#[ensures(result@ == a@ + 2)]
pub fn add_one(a: i64) -> i64 {
    a + 1
}
