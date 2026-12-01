{-# OPTIONS --safe --without-K #-}
-- Positive control: must check. 2 + 2 = 4 by computation.
module Positive where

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

four : Nat
four = suc (suc two)

two+two≡four : (two + two) ≡ four
two+two≡four = refl
