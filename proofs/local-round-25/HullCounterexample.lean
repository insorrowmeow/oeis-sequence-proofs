import IDP
import FromLattice

/-! The bounded Ehrhart numerator is characterized by the first 1165 counts.
The points counted here are integer points of dilates of the real convex hull
of the independent-set indicators, in the ambient integer lattice. -/
namespace FerroniCertificate.HullCounterexample
open FerroniCertificate FerroniCertificate.Counting FerroniCertificate.Numerator
open FerroniCertificate.FromLattice FerroniCertificate.Example1164

def MatchesHullCounts (cs : List ℤ) : Prop :=
  cs.length ≤ 1164 + 1 ∧ ∀ t ≤ 1164,
    transform (fun k => (Nat.choose (1164+k) k : ℤ)) (term cs) t =
      (Nat.card (HullLattice 3 561 600 t) : ℤ)

theorem coefficient_certificate : MatchesHullCounts coeffs := by
  refine ⟨length_certificate, fun t ht => ?_⟩
  rw [hullLattice_card]
  exact (count_transform t ht).symm

theorem hull_numerator_not_realRooted {cs : List ℤ} (h : MatchesHullCounts cs) :
    ¬RealRooted (ofCoeffs cs) := by
  apply independence_numerator_not_realRooted cs h.1
  intro t ht
  rw [← hullLattice_card]
  exact h.2 t ht

theorem counterexample :
    MatchesHullCounts coeffs ∧ ¬RealRooted (ofCoeffs coeffs) :=
  ⟨coefficient_certificate, hull_numerator_not_realRooted coefficient_certificate⟩

#print axioms counterexample
end FerroniCertificate.HullCounterexample
