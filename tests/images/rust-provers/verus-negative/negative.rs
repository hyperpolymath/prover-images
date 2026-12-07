// SPDX-License-Identifier: MPL-2.0
// Negative control: the postcondition is FALSE (the body adds 1, the contract
// says 2), so Verus must reject it with "postcondition not satisfied".
use vstd::prelude::*;

verus! {

fn add_one(x: u32) -> (r: u32)
    requires
        x < 100,
    ensures
        r == x + 2,
{
    x + 1
}

fn main() {}

} // verus!
