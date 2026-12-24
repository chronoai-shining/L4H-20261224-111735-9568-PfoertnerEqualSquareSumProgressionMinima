import CompleteEndpoints

namespace PfoertnerChecks

theorem equal_minima_through33 (n : Nat) (start : 13 ≤ n) (stop : n ≤ 33) :
    ∃ m, pfoertnerMinimum 0 n m ∧ pfoertnerMinimum 1 n m := by
  interval_cases n
  · exact ⟨2225, minimum13, endpoint13,
      fun t ht => minimum13.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2309, minimum14, endpoint14,
      fun t ht => minimum14.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2393, minimum15, endpoint15,
      fun t ht => minimum15.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2477, minimum16, endpoint16,
      fun t ht => minimum16.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2561, minimum17, endpoint17,
      fun t ht => minimum17.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2645, minimum18, endpoint18,
      fun t ht => minimum18.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2729, minimum19, endpoint19,
      fun t ht => minimum19.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2813, minimum20, endpoint20,
      fun t ht => minimum20.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨2897, minimum21, endpoint21,
      fun t ht => minimum21.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨71633, minimum22, endpoint22,
      fun t ht => minimum22.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨479581, minimum23, endpoint23,
      fun t ht => minimum23.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨664445, minimum24, endpoint24,
      fun t ht => minimum24.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨685697, minimum25, endpoint25,
      fun t ht => minimum25.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨1141625, minimum26, endpoint26,
      fun t ht => minimum26.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨1184129, minimum27, endpoint27,
      fun t ht => minimum27.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨4281133, minimum28, endpoint28,
      fun t ht => minimum28.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨4344889, minimum29, endpoint29,
      fun t ht => minimum29.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨4408645, minimum30, endpoint30,
      fun t ht => minimum30.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨25371361, minimum31, endpoint31,
      fun t ht => minimum31.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨26143825, minimum32, endpoint32,
      fun t ht => minimum32.2 t (endpoint_weaken (by decide) ht)⟩
  · exact ⟨33344305, minimum33, endpoint33,
      fun t ht => minimum33.2 t (endpoint_weaken (by decide) ht)⟩

end PfoertnerChecks
