import Jet
import Mathlib.Algebra.BigOperators.Fin

/-! Triangular uniqueness of a bounded Ehrhart numerator from the
first dimension+1 lattice counts. The only condition on the
denominator-series coefficients is a constant coefficient of one. -/
namespace FerroniCertificate.Numerator
open Polynomial
open FerroniCertificate

def transform (w h : ℕ → ℤ) (t : ℕ) : ℤ :=
  ∑ i : Fin (t+1), h i * w (t-i)

theorem transform_unique_upto {w f g : ℕ → ℤ} (hw : w 0 = 1) {N : ℕ}
    (h : ∀ t ≤ N, transform w f t = transform w g t) :
    ∀ t ≤ N, f t = g t := by
  intro t
  induction t using Nat.strong_induction_on with
  | h t ih =>
    intro ht
    have eq := h t ht
    unfold transform at eq
    rw [Fin.sum_univ_castSucc,Fin.sum_univ_castSucc] at eq
    have lower : (∑ i : Fin t, f i.castSucc * w (t-i.castSucc.val)) =
        ∑ i : Fin t, g i.castSucc * w (t-i.castSucc.val) := by
      apply Finset.sum_congr rfl
      intro i _
      change f i * w (t-i.val) = g i * w (t-i.val)
      rw [ih i i.isLt (le_trans (Nat.le_of_lt i.isLt) ht)]
    rw [lower] at eq
    simpa [hw] using eq

def term (cs : List ℤ) (k : ℕ) : ℤ := cs[k]?.getD 0

theorem coeff_ofCoeffs (cs : List ℤ) (j : ℕ) :
    (ofCoeffs cs).coeff j = (term cs j : ℝ) := by
  induction cs generalizing j with
  | nil => simp [ofCoeffs,term]
  | cons c cs ih =>
    cases j with
    | zero => simp [ofCoeffs,term]
    | succ k =>
      rw [ofCoeffs,coeff_add,coeff_C,if_neg (by omega),zero_add,coeff_X_mul]
      exact ih k

theorem ofCoeffs_unique {w : ℕ → ℤ} (hw : w 0 = 1) {N : ℕ}
    {cs ds : List ℤ} (hc : cs.length ≤ N+1) (hd : ds.length ≤ N+1)
    (h : ∀ t ≤ N, transform w (term cs) t = transform w (term ds) t) :
    ofCoeffs cs = ofCoeffs ds := by
  ext k
  rw [coeff_ofCoeffs,coeff_ofCoeffs]
  by_cases hk : k ≤ N
  · exact congrArg (fun z : ℤ => (z : ℝ)) (transform_unique_upto hw h k hk)
  · have csEnd : cs.length ≤ k := by omega
    have dsEnd : ds.length ≤ k := by omega
    simp [term,List.getElem?_eq_none csEnd,List.getElem?_eq_none dsEnd]

theorem ehrhart_numerator_unique (n : ℕ) {cs ds : List ℤ}
    (hc : cs.length ≤ n+1) (hd : ds.length ≤ n+1)
    (h : ∀ t ≤ n, transform (fun k => Nat.choose (n+k) k) (term cs) t =
      transform (fun k => Nat.choose (n+k) k) (term ds) t) : ofCoeffs cs = ofCoeffs ds :=
  ofCoeffs_unique (by simp) hc hd h

#print axioms ehrhart_numerator_unique
end FerroniCertificate.Numerator
