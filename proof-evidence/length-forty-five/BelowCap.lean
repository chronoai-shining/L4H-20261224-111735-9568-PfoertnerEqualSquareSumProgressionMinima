import Critical

namespace Pfoertner

/-- A nonnegative-coordinate upper bound suffices once critical square terms
    have been excluded through that bound. -/
theorem compareCriticalFromNonnegative {n B : ℕ} (len : 38 ≤ n)
    (cap : pfoertnerEnd 0 n B) (none : ¬ critical n B) :
    ∃ m : ℕ, m ≤ B ∧ pfoertnerMinimum 0 n m ∧ pfoertnerMinimum 1 n m := by
  classical
  have existsEnd : ∃ m, pfoertnerEnd 0 n m := ⟨B, cap⟩
  let m := Nat.find existsEnd
  have least : ∀ t, pfoertnerEnd 0 n t → m ≤ t := fun _ h => Nat.find_min' existsEnd h
  have low : pfoertnerEnd 0 n m := Nat.find_spec existsEnd
  refine ⟨m, least B cap, ⟨low, least⟩, ?_, fun t h => least t (relax h)⟩
  obtain ⟨a,d,h,endEq⟩ := low
  have minimal : pfoertnerMinimum 0 n (a + (n - 1) * d) :=
    ⟨⟨a,d,h,rfl⟩, endEq ▸ least⟩
  have bounded : a + (n - 1) * d ≤ B := minimal.2 _ cap
  refine ⟨a,d,⟨h.1,?_⟩,endEq⟩
  intro j hj
  by_contra fail
  obtain ⟨q,eq⟩ := squareOnly (h.2 j hj) fail
  have negative : ¬ pfoertnerSquareSum 1 (q^2) := eq ▸ fail
  obtain ⟨odd,factors⟩ := rough (by omega) h minimal eq negative
  obtain ⟨k,rfl⟩ := step38 len h
  have positive := h.1
  have pk : 0 < k := by omega
  apply none
  refine ⟨q,k,j,pk,hj,?_,?_,odd,factors,?_,?_⟩
  · rw [← eq]
    omega
  · rw [← eq, add_assoc, ← add_mul, show j + (n - 1 - j) = n - 1 by omega]
    exact bounded
  · intro p prime hp pn nd
    have : Fact p.Prime := ⟨prime⟩
    exact fromSquare hp pn h nd hj eq
  · intro i hi
    rw [← eq, Nat.add_sub_cancel]
    exact h.2 i hi

#print axioms compareCriticalFromNonnegative

end Pfoertner
