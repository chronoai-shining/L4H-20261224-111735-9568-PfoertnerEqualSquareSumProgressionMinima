import Position

namespace Pfoertner

/-- The only admissible multiple of 23 in a primitive 45-term progression with
    step coprime to 23 is its middle term, and it is a multiple of 529. -/
theorem lengthFortyFive_center {a d : ℕ}
    (least : pfoertnerMinimum 0 45 (a + (45 - 1) * d))
    (h : pfoertnerProgression 0 45 a d) :
    (23 ∣ d ∧ ¬ 23 ∣ a) ∨
    (¬ 23 ∣ d ∧ 529 ∣ a + 22 * d ∧
      ∀ j : ℕ, j < 45 → (23 ∣ a + j * d ↔ j = 22)) := by
  have : Fact (Nat.Prime 23) := ⟨by decide⟩
  by_cases hd : 23 ∣ d
  · exact Or.inl ⟨hd, primitive (p := 23) (by decide) (by decide) h least hd⟩
  · obtain ⟨i, small, large, div⟩ := forcedIndex (p := 23) (by decide) (by decide) h hd
    have ei : i = 22 := by omega
    subst i
    refine Or.inr ⟨hd, div, ?_⟩
    intro j hj
    constructor
    · intro dj
      obtain ⟨lo, hi⟩ := isolated (p := 23) (by decide) h hd hj dj
      omega
    · rintro rfl
      exact dvd_trans (show 23 ∣ 529 by decide) div

theorem lengthFortyFive_squareLane {a d q j : ℕ}
    (h : pfoertnerProgression 0 45 a d) (hd : ¬ 23 ∣ d)
    (hj : j < 45) (eq : a + j * d = q^2) :
    (q^2 + 22 * d) % 529 = (j * d) % 529 ∧ (23 ∣ q ↔ j = 22) := by
  have : Fact (Nat.Prime 23) := ⟨by decide⟩
  obtain ⟨i, hi, small, _, _, step⟩ :=
    fromSquare (p := 23) (by decide) (by decide) h hd hj eq
  have ei : i = 22 := by omega
  subst i
  refine ⟨step, ?_⟩
  constructor
  · intro div
    have dj : 23 ∣ a + j * d := by rw [eq, sq]; exact dvd_mul_of_dvd_left div q
    obtain ⟨lo, hi⟩ := isolated (p := 23) (by decide) h hd hj dj
    omega
  · rintro rfl
    obtain ⟨k, small, large, div⟩ :=
      forcedIndex (p := 23) (by decide) (by decide) h hd
    have ek : k = 22 := by omega
    subst k
    rw [eq, pow_two q] at div
    exact (Fact.out : Nat.Prime 23).dvd_mul.mp
      (dvd_trans (show 23 ∣ 23 ^ 2 by decide) div) |>.elim id id

theorem stepFortySix {n a d : ℕ} (len : 46 ≤ n) (h : pfoertnerProgression 0 n a d) :
    403788 ∣ d := by
  have : Fact (Nat.Prime 23) := ⟨by decide⟩
  exact (show Nat.Coprime 17556 23 by decide).mul_dvd_of_dvd_of_dvd
    (step38 (by omega) h) (oddStep (p := 23) (by decide) (by omega) h)

#print axioms lengthFortyFive_center
#print axioms lengthFortyFive_squareLane
#print axioms stepFortySix

end Pfoertner
