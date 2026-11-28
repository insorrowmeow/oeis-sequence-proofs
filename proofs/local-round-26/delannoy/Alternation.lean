import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Topology.Algebra.Polynomial
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.Choose

namespace DelannoySquare
open Polynomial

/-- The final zero count used after combining the two sets of sample points. -/
theorem exhaust_negative_samples {p : ℝ[X]} {n : ℕ} (hp : p ≠ 0)
    (deg : p.natDegree = n) (points : Fin (n+1) → ℝ) (order : StrictAnti points)
    (negative : ∀ i, points i < 0)
    (cross : ∀ i : Fin n, p.eval (points i.castSucc) * p.eval (points i.succ) < 0) :
    p.Splits (RingHom.id ℝ) ∧ p.roots.Nodup ∧ ∀ r ∈ p.roots, r < 0 := by
  classical
  have gap (i : Fin n) : ∃ r ∈ Set.Ioo (points i.succ) (points i.castSucc), p.eval r=0 := by
    have h := (order (Fin.castSucc_lt_succ_iff.mpr (le_refl i))).le
    rcases mul_neg_iff.mp (cross i) with ⟨ha,hb⟩ | ⟨ha,hb⟩
    · exact intermediate_value_Ioo h p.continuousOn ⟨hb,ha⟩
    · exact intermediate_value_Ioo' h p.continuousOn ⟨ha,hb⟩
  choose root loc zero using gap
  have rorder : StrictAnti root := by
    intro i j h
    exact (loc j).2.trans_le ((order.antitone (Fin.succ_le_castSucc_iff.mpr h)).trans (loc i).1.le)
  let s := Finset.univ.image root
  have sub : s ⊆ p.roots.toFinset := by
    intro r hr
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hr
    exact Multiset.mem_toFinset.mpr ((Polynomial.mem_roots hp).mpr (zero i))
  have size : s.card=n := by simp [s, Finset.card_image_of_injective _ rorder.injective]
  have low := Finset.card_le_card sub
  have high := Polynomial.card_roots' p
  have mid := Multiset.toFinset_card_le p.roots
  have e : s = p.roots.toFinset := Finset.eq_of_subset_of_card_le sub (by omega)
  refine ⟨splits_iff_card_roots.mpr (by omega),
    Multiset.toFinset_card_eq_card_iff_nodup.mp (by omega), ?_⟩
  intro r hr
  have hr' := Multiset.mem_toFinset.mpr hr
  rw [← e] at hr'
  obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hr'
  exact (loc i).2.trans (negative _)

#print axioms exhaust_negative_samples
end DelannoySquare
