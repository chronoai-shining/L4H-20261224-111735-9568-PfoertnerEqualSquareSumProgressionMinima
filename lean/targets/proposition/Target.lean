import Mathlib.Data.Nat.Basic

def pfoertnerSquareSum (lo t : ℕ) : Prop :=
  ∃ x y : ℕ, lo ≤ x ∧ lo ≤ y ∧ t = x ^ 2 + y ^ 2

def pfoertnerProgression (lo n a d : ℕ) : Prop :=
  0 < d ∧ ∀ i : ℕ, i < n → pfoertnerSquareSum lo (a + i * d)

def pfoertnerEnd (lo n m : ℕ) : Prop :=
  ∃ a d : ℕ, pfoertnerProgression lo n a d ∧ m = a + (n - 1) * d

def pfoertnerMinimum (lo n m : ℕ) : Prop :=
  pfoertnerEnd lo n m ∧ ∀ t : ℕ, pfoertnerEnd lo n t → m ≤ t

def wishpool_target_prop : Prop :=
  ∀ n : ℕ, 13 ≤ n → ∃ m : ℕ, pfoertnerMinimum 0 n m ∧ pfoertnerMinimum 1 n m
