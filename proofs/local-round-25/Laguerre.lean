import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.Polynomial.Reverse
import Mathlib.Analysis.Calculus.LocalExtr.Polynomial
import Mathlib.Tactic.Ring

/-! A necessary test for all zeros to be real, valid also after
reversal and any number of differentiations. -/
namespace FerroniCertificate

open Polynomial

abbrev RealRooted (p : ℝ[X]) := p.Splits (RingHom.id ℝ)

noncomputable def laguerre (p : ℝ[X]) (x : ℝ) : ℝ :=
  p.derivative.eval x ^ 2 - p.eval x * p.derivative.derivative.eval x

theorem laguerre_mul (p q : ℝ[X]) (x : ℝ) :
    laguerre (p*q) x = (q.eval x)^2 * laguerre p x + (p.eval x)^2 * laguerre q x := by
  simp only [laguerre, derivative_mul, derivative_add, eval_mul, eval_add]
  ring

private theorem split_induction {P : ℝ[X] → Prop}
    (hc : ∀ c, P (C c)) (hl : ∀ a, P (X - C a))
    (hm : ∀ p q, P p → P q → P (p*q)) {p} (hp : RealRooted p) : P p := by
  have prod (s : Multiset ℝ) : P ((s.map fun a => (X : ℝ[X])-C a).prod) := by
    induction s using Multiset.induction_on with
    | empty => simpa using hc 1
    | cons a s ih =>
      simp only [Multiset.map_cons, Multiset.prod_cons]
      exact hm _ _ (hl a) ih
  conv => arg 1; rw [eq_prod_roots_of_splits_id hp]
  exact hm _ _ (hc _) (prod _)

theorem laguerre_nonneg {p : ℝ[X]} (hp : RealRooted p) (x : ℝ) : 0 ≤ laguerre p x := by
  refine split_induction (P := fun p => 0 ≤ laguerre p x) ?_ ?_ ?_ hp
  · intro c; simp [laguerre]
  · intro a; simp [laguerre]
  · intro p q h j
    rw [laguerre_mul]
    exact add_nonneg (mul_nonneg (sq_nonneg _) h) (mul_nonneg (sq_nonneg _) j)

theorem realRooted_reverse {p : ℝ[X]} (hp : RealRooted p) : RealRooted p.reverse := by
  refine split_induction (P := fun p => RealRooted p.reverse) ?_ ?_ ?_ hp
  · intro c; rw [reverse_C]; exact splits_C _ _
  · intro a
    apply splits_of_natDegree_le_one
    exact (reverse_natDegree_le _).trans (le_of_eq (natDegree_X_sub_C _))
  · intro p q h j
    rw [reverse_mul_of_domain]
    exact splits_mul _ h j

theorem realRooted_derivative {p : ℝ[X]} (hp : RealRooted p) : RealRooted p.derivative := by
  apply splits_iff_card_roots.mpr
  have h := card_roots_le_derivative p
  rw [splits_iff_card_roots.mp hp] at h
  have u := natDegree_derivative_le p
  have v := card_roots' p.derivative
  omega

theorem realRooted_iterate {p : ℝ[X]} (hp : RealRooted p) (k : ℕ) :
    RealRooted (derivative^[k] p) := by
  induction k with
  | zero => exact hp
  | succ k ih =>
    rw [Function.iterate_succ_apply']
    exact realRooted_derivative ih

theorem not_realRooted_of_laguerre {p : ℝ[X]} {k : ℕ} {x : ℝ}
    (h : laguerre (derivative^[k] p) x < 0) : ¬ RealRooted p :=
  fun hp => (not_lt_of_ge (laguerre_nonneg (realRooted_iterate hp k) x)) h

theorem not_realRooted_of_reverse_laguerre {p : ℝ[X]} {k : ℕ} {x : ℝ}
    (h : laguerre (derivative^[k] p.reverse) x < 0) : ¬ RealRooted p :=
  fun hp => not_realRooted_of_laguerre h (realRooted_reverse hp)

#print axioms not_realRooted_of_reverse_laguerre
end FerroniCertificate
