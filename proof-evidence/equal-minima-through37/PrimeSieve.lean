import Target
import Mathlib.Tactic

namespace PfoertnerChecks

def squareZeroCondition (p : Nat) : Prop :=
  ∀ x y : Fin p, p ∣ x.val^2+y.val^2 → x.val=0 ∧ y.val=0

def zeroHitCondition (p : Nat) : Prop :=
  ∀ a d : Fin p, d.val ≠ 0 → ∃ k : Fin p, p ∣ a.val+k.val*d

private theorem termResidue (a d i p : Nat) :
    (a+i*d)%p = (a%p+i*(d%p))%p := by
  nth_rw 1 [Nat.add_mod]
  have right : (i*d)%p = (i*(d%p))%p := by
    rw [Nat.mul_mod i d, Nat.mul_mod i (d%p), Nat.mod_mod]
  rw [right, Nat.add_mod (a%p) (i*(d%p)), Nat.mod_mod]

private theorem square_div_square {lo t p : Nat} (positive : 0 < p)
    (zero : squareZeroCondition p) (h : pfoertnerSquareSum lo t) (divides : p ∣ t) :
    p^2 ∣ t := by
  obtain ⟨x,y,_,_,rfl⟩ := h
  have residues : (x^2+y^2)%p = ((x%p)^2+(y%p)^2)%p := by
    rw [Nat.add_mod, Nat.pow_mod x, Nat.pow_mod y, ← Nat.add_mod]
  have hp : p ∣ (x%p)^2+(y%p)^2 := Nat.dvd_of_mod_eq_zero
    (residues.symm.trans (Nat.mod_eq_zero_of_dvd divides))
  obtain ⟨xx,yy⟩ := zero ⟨x%p,Nat.mod_lt _ positive⟩ ⟨y%p,Nat.mod_lt _ positive⟩ hp
  obtain ⟨u,rfl⟩ := Nat.dvd_of_mod_eq_zero xx
  obtain ⟨v,rfl⟩ := Nat.dvd_of_mod_eq_zero yy
  exact ⟨u^2+v^2, by ring⟩

theorem progression_prime_sieve {lo n a d p : Nat} (positive : 0 < p)
    (zero : squareZeroCondition p) (hit : zeroHitCondition p) (length : p ≤ n)
    (valid : pfoertnerProgression lo n a d) (step : ¬ p ∣ d) :
    ∃ k, n-p ≤ k ∧ k < p ∧ p^2 ∣ a+k*d := by
  have residue : d%p ≠ 0 := fun h => step (Nat.dvd_of_mod_eq_zero h)
  obtain ⟨k,hk⟩ := hit ⟨a%p,Nat.mod_lt _ positive⟩ ⟨d%p,Nat.mod_lt _ positive⟩ residue
  have first : p ∣ a+k.val*d := Nat.dvd_of_mod_eq_zero (by
    rw [termResidue]
    exact Nat.mod_eq_zero_of_dvd hk)
  have powerFirst := square_div_square positive zero (valid.2 k.val (k.isLt.trans_le length)) first
  refine ⟨k.val, ?_, k.isLt, powerFirst⟩
  by_contra! smaller
  have second : p ∣ a+(k.val+p)*d := by
    rw [Nat.add_mul, ← Nat.add_assoc]
    exact Nat.dvd_add first (dvd_mul_right p d)
  have powerSecond := square_div_square positive zero (valid.2 (k.val+p) (by omega)) second
  rw [Nat.add_mul, ← Nat.add_assoc] at powerSecond
  have multiple := (Nat.dvd_add_iff_right powerFirst).mpr powerSecond
  rw [pow_two] at multiple
  exact step (Nat.dvd_of_mul_dvd_mul_left positive multiple)

theorem sieve19 {lo n a d : Nat} (length : 19 ≤ n)
    (valid : pfoertnerProgression lo n a d) (step : ¬ 19 ∣ d) :
    ∃ k, n-19 ≤ k ∧ k < 19 ∧ 361 ∣ a+k*d :=
  progression_prime_sieve (by decide)
    (by unfold squareZeroCondition; decide +kernel)
    (by unfold zeroHitCondition; decide +kernel) length valid step

theorem sieve23 {lo n a d : Nat} (length : 23 ≤ n)
    (valid : pfoertnerProgression lo n a d) (step : ¬ 23 ∣ d) :
    ∃ k, n-23 ≤ k ∧ k < 23 ∧ 529 ∣ a+k*d :=
  progression_prime_sieve (by decide)
    (by unfold squareZeroCondition; decide +kernel)
    (by unfold zeroHitCondition; decide +kernel) length valid step

theorem sieve31 {lo n a d : Nat} (length : 31 ≤ n)
    (valid : pfoertnerProgression lo n a d) (step : ¬ 31 ∣ d) :
    ∃ k, n-31 ≤ k ∧ k < 31 ∧ 961 ∣ a+k*d :=
  progression_prime_sieve (by decide)
    (by unfold squareZeroCondition; decide +kernel)
    (by unfold zeroHitCondition; decide +kernel) length valid step

theorem step_div_nineteen {lo n a d : Nat} (length : 38 ≤ n)
    (valid : pfoertnerProgression lo n a d) : 19 ∣ d := by
  by_contra missing
  obtain ⟨k, lower, upper, _⟩ := sieve19 (by omega) valid missing
  omega

end PfoertnerChecks
