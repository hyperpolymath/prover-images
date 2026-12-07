// SPDX-License-Identifier: MPL-2.0
// Positive control: the postcondition is true, so Verus must verify it.
use vstd::prelude::*;

verus! {

fn add_one(x: u32) -> (r: u32)
    requires
        x < 100,
    ensures
        r == x + 1,
{
    x + 1
}

fn main() {}

} // verus!
