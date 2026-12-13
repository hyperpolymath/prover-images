// SPDX-License-Identifier: MPL-2.0
#[cfg(kani)]
#[kani::proof]
fn add_one_false_bound() {
    let x: u8 = kani::any();
    kani::assume(x < 10);
    assert!(x + 1 < 10);
}
fn main() {}
