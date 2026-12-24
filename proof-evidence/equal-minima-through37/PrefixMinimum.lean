import Target
import Mathlib.Tactic

namespace PfoertnerLongProgressions

theorem prefix_minimum_bound {lo k n first difference minimum : Nat}
    (positive : 1 ≤ k) (length : k ≤ n)
    (valid : pfoertnerProgression lo n first difference)
    (minimizes : pfoertnerMinimum lo k minimum) :
    minimum+(n-k)*difference ≤ first+(n-1)*difference := by
  have prefixValid : pfoertnerProgression lo k first difference :=
    ⟨valid.1, fun _ hi => valid.2 _ (hi.trans_le length)⟩
  have lower := minimizes.2 _ ⟨first,difference,prefixValid,rfl⟩
  have split : n-1 = (k-1)+(n-k) := by omega
  rw [split, Nat.add_mul, ← Nat.add_assoc]
  exact Nat.add_le_add_right lower _

theorem next_length_start_and_step_bounds {lo n first difference minimum cap : Nat}
    (length : 1 ≤ n) (valid : pfoertnerProgression lo (n+1) first difference)
    (minimizes : pfoertnerMinimum lo n minimum) (bounded : first+n*difference ≤ cap) :
    minimum-(n-1)*difference ≤ first ∧ difference ≤ cap-minimum := by
  have prefixValid : pfoertnerProgression lo n first difference :=
    ⟨valid.1,fun i hi => valid.2 i (by omega)⟩
  have lower := minimizes.2 _ ⟨first,difference,prefixValid,rfl⟩
  have upper := prefix_minimum_bound length (Nat.le_succ _) valid minimizes
  have suffixLength : n+1-n=1 := by omega
  have lastIndex : n+1-1=n := by omega
  rw [suffixLength, lastIndex, one_mul] at upper
  omega

end PfoertnerLongProgressions
