{-# OPTIONS --safe --without-K #-}
-- Negative control: must be REJECTED. Claims 2 + 2 = 5.
module Negative where

data Nat : Set where
  zero : Nat
  suc  : Nat → Nat

_+_ : Nat → Nat → Nat
zero  + n = n
suc m + n = suc (m + n)

data _≡_ {A : Set} (x : A) : A → Set where
  refl : x ≡ x

two : Nat
two = suc (suc zero)

five : Nat
five = suc (suc (suc two))

two+two≡five : (two + two) ≡ five
two+two≡five = refl
