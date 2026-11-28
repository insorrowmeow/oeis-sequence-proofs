import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Polynomial.Eval.Degree
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

namespace DelannoySquare

/-- Row recurrence with diagonal-step weight d, by the last step of a Delannoy path. -/
def row {R : Type*} [CommRing R] (d x : R) : ℕ → R
  | 0 => 1
  | 1 => 1+x
  | n+2 => (1+x)*row d x (n+1) + (d*x)*row d x n

theorem divided {R : Type*} [CommRing R] (d u v x : R)
    (h₁ : u+v=1+x) (h₂ : u*v = -(d*x)) (n : ℕ) :
    (u-v)*row d x n = u^(n+1)-v^(n+1) := by
  have hx : d*x = -(u*v) := by rw [h₂, neg_neg]
  induction n using Nat.twoStepInduction with
  | zero => simp [row]
  | one =>
    simp only [row]
    rw [← h₁]
    ring
  | more n h₀ h₁' =>
    change (u-v)*((1+x)*row d x (n+1) + (d*x)*row d x n) = _
    rw [show (u-v)*((1+x)*row d x (n+1) + (d*x)*row d x n) =
          (1+x)*((u-v)*row d x (n+1)) + (d*x)*((u-v)*row d x n) by ring,
        h₁',h₀,← h₁,hx]
    simp only [pow_succ]
    ring

/-- The divided difference persists after using an arbitrary row as weights.
For the Delannoy weights the left side is the row of the matrix square. -/
theorem weighted_divided {R : Type*} [CommRing R] (d u v x : R)
    (h₁ : u+v=1+x) (h₂ : u*v = -(d*x)) (w : ℕ → R) (N : ℕ) :
    (u-v)*(∑ j ∈ Finset.range (N+1), w j * row d x j) =
      u*(∑ j ∈ Finset.range (N+1), w j * u^j) -
      v*(∑ j ∈ Finset.range (N+1), w j * v^j) := by
  simp only [Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  calc
    (u-v)*(w j*row d x j) = w j*((u-v)*row d x j) := by ring
    _ = w j*(u^(j+1)-v^(j+1)) := by rw [divided d u v x h₁ h₂]
    _ = _ := by ring

open Polynomial

theorem eval_row {R : Type*} [CommRing R] (a z : R) (n : ℕ) :
    (row (C a) X n).eval z = row a z n := by
  induction n using Nat.twoStepInduction with
  | zero => simp [row]
  | one => simp [row]
  | more n h₀ h₁ => simp only [row, eval_add, eval_mul, eval_one, eval_X, eval_C, h₁, h₀]

/-- Product of two weighted Delannoy triangles, evaluated in row n at x. -/
noncomputable def productRow {R : Type*} [CommRing R] (a b x : R) (n : ℕ) : R :=
  let p := row (C a) X n
  ∑ j ∈ Finset.range (p.natDegree+1), p.coeff j * row b x j

theorem product_identity {R : Type*} [CommRing R] (a b u v x : R) (n : ℕ)
    (h₁ : u+v=1+x) (h₂ : u*v = -(b*x)) :
    (u-v)*productRow a b x n = u*row a u n-v*row a v n := by
  let p := row (C a) X n
  unfold productRow
  rw [weighted_divided b u v x h₁ h₂]
  rw [← Polynomial.eval_eq_sum_range, ← Polynomial.eval_eq_sum_range, eval_row, eval_row]

/-- Sine formula, without division, for actual ordinary row values. -/
theorem trig_row (d x a θ : ℝ) (h₁ : 1+x = 2*a*Real.cos θ) (h₂ : d*x = -a^2)
    (n : ℕ) : row d x n * Real.sin θ = a^n * Real.sin ((n+1:ℕ)*θ) := by
  induction n using Nat.twoStepInduction with
  | zero => simp [row]
  | one =>
    change (1+x)*Real.sin θ = a^1 * Real.sin (2*θ)
    rw [pow_one, h₁, Real.sin_two_mul]
    ring
  | more n h₀ h₁' =>
    change ((1+x)*row d x (n+1) + (d*x)*row d x n)*Real.sin θ = _
    rw [show ((1+x)*row d x (n+1) + (d*x)*row d x n)*Real.sin θ =
            (1+x)*(row d x (n+1)*Real.sin θ) + (d*x)*(row d x n*Real.sin θ) by ring,
        h₁',h₀,h₁,h₂]
    have sine := Real.sin_add ((n+2:ℕ)*θ) θ
    have sine' := Real.sin_sub ((n+2:ℕ)*θ) θ
    have plus : ((n+2:ℕ):ℝ)*θ+θ = ((n+2+1:ℕ):ℝ)*θ := by push_cast; ring
    have minus : ((n+2:ℕ):ℝ)*θ-θ = ((n+1:ℕ):ℝ)*θ := by push_cast; ring
    rw [plus] at sine
    rw [minus] at sine'
    rw [sine,sine']
    simp only [pow_succ]
    ring

/-- The decisive strict exterior bound, valid for every row including row zero. -/
theorem exterior_amplitude (n : ℕ) {d s t α β : ℝ}
    (hd : 0 < d) (hs : 0 < s) (hst : s<t) (hprod : 1 < s*t)
    (srow : 1-s = 2*Real.sqrt (d*s)*Real.cos α)
    (trow : 1-t = 2*Real.sqrt (d*t)*Real.cos β)
    (hα : 0 < Real.sin α) (hβ : 0 < Real.sin β)
    (peak : |Real.sin ((n+1:ℕ)*β)| = 1) :
    |s * row d (-s) n| < |t * row d (-t) n| := by
  have ht := lt_trans hs hst
  have hs' := mul_pos hd hs
  have ht' := mul_pos hd ht
  have sin_order : Real.sin β < Real.sin α := by
    have pol (z θ : ℝ) (hz : 0 < d*z) (h : 1-z = 2*Real.sqrt (d*z)*Real.cos θ) :
        (1-z)^2 = 4*d*z*(Real.cos θ)^2 := by
      rw [h]
      calc
        _ = 4*(Real.sqrt (d*z))^2*(Real.cos θ)^2 := by ring
        _ = _ := by rw [Real.sq_sqrt hz.le]; ring
    have diff : (t-s)*(s*t-1) =
        (4*d*s*t)*((Real.cos β)^2-(Real.cos α)^2) := by
      calc
        _ = (1-t)^2*s-(1-s)^2*t := by ring
        _ = _ := by rw [pol t β ht' trow, pol s α hs' srow]; ring
    have pos := mul_pos (sub_pos.mpr hst) (sub_pos.mpr hprod)
    rw [diff] at pos
    have hc := pos_of_mul_pos_right pos (show 0 ≤ 4*d*s*t by positivity)
    by_contra! H
    have := sq_le_sq' (by linarith : -(Real.sin β) ≤ Real.sin α) H
    linarith [Real.sin_sq_add_cos_sq α, Real.sin_sq_add_cos_sq β]
  have fs := trig_row d (-s) (Real.sqrt (d*s)) α srow (by rw [Real.sq_sqrt hs'.le]; ring) n
  have ft := trig_row d (-t) (Real.sqrt (d*t)) β trow (by rw [Real.sq_sqrt ht'.le]; ring) n
  have abs_s := congrArg abs fs
  have abs_t := congrArg abs ft
  simp only [abs_mul, abs_of_pos hα, abs_of_nonneg (pow_nonneg (Real.sqrt_nonneg (d*s)) n)] at abs_s
  simp only [abs_mul, abs_of_pos hβ, abs_of_nonneg (pow_nonneg (Real.sqrt_nonneg (d*t)) n),
    peak, mul_one] at abs_t
  have os : |Real.sin ((n+1:ℕ)*α)| ≤ 1 := abs_le.mpr
    ⟨Real.neg_one_le_sin _,Real.sin_le_one _⟩
  have sBound : |row d (-s) n| * Real.sin α ≤ (Real.sqrt (d*s))^n := by
    rw [abs_s]
    exact mul_le_of_le_one_right (pow_nonneg (Real.sqrt_nonneg (d*s)) _) os
  have rootPow : (Real.sqrt (d*s))^n ≤ (Real.sqrt (d*t))^n :=
    pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_left hst.le hd.le)) n
  have sToT : |row d (-s) n| ≤ |row d (-t) n| := by
    have h : |row d (-s) n| * Real.sin β ≤ |row d (-t) n| * Real.sin β := by
      rw [abs_t]
      exact (mul_le_mul_of_nonneg_left sin_order.le (abs_nonneg _)).trans (sBound.trans rootPow)
    exact le_of_mul_le_mul_right h hβ
  have rowPos : 0 < |row d (-t) n| := by
    have pos : 0 < (Real.sqrt (d*t))^n := pow_pos (Real.sqrt_pos.mpr ht') n
    rw [← abs_t] at pos
    exact pos_of_mul_pos_left pos hβ.le
  rw [abs_mul,abs_mul,abs_of_pos hs,abs_of_pos ht]
  exact (mul_le_mul_of_nonneg_left sToT hs.le).trans_lt (mul_lt_mul_of_pos_right hst rowPos)

/-- At an exterior sample the product row has exactly the sign of the peak. -/
theorem exterior_sample_sign (n : ℕ) {a b s t x α β ε : ℝ}
    (ha : 0 < a) (hs : 0 < s) (hst : s<t) (hprod : 1 < s*t)
    (h₁ : (-s)+(-t) = 1+x) (h₂ : (-s)*(-t) = -(b*x))
    (srow : 1-s = 2*Real.sqrt (a*s)*Real.cos α)
    (trow : 1-t = 2*Real.sqrt (a*t)*Real.cos β)
    (hα : 0 < Real.sin α) (hβ : 0 < Real.sin β)
    (he : ε = 1 ∨ ε = -1) (peak : Real.sin ((n+1:ℕ)*β) = ε) :
    0 < ε * productRow a b x n := by
  have ht := hs.trans hst
  have hap := mul_pos ha ht
  have ht' := trig_row a (-t) (Real.sqrt (a*t)) β trow (by rw [Real.sq_sqrt hap.le]; ring) n
  rw [peak] at ht'
  have hsq := product_identity a b (-s) (-t) x n h₁ h₂
  have identity : (t-s)*productRow a b x n = t*row a (-t) n - s*row a (-s) n := by
    linear_combination hsq
  have peak_abs : |Real.sin ((n+1:ℕ)*β)| = 1 := by
    rw [peak]
    rcases he with h | h <;> simp [h]
  have bound := exterior_amplitude n ha hs hst hprod srow trow hα hβ peak_abs
  have hp : 0 < (Real.sqrt (a*t))^n := pow_pos (Real.sqrt_pos.mpr hap) n
  rcases he with rfl | rfl
  · rw [mul_one] at ht'
    have pr : 0 < row a (-t) n := pos_of_mul_pos_left (ht' ▸ hp) hβ.le
    rw [abs_of_pos (mul_pos ht pr)] at bound
    have greater := (le_abs_self _).trans_lt bound
    have H := sub_pos.mpr greater
    rw [← identity] at H
    simpa using pos_of_mul_pos_right H (sub_nonneg.mpr hst.le)
  · rw [mul_neg_one] at ht'
    have pr : row a (-t) n < 0 := by
      apply lt_of_not_ge
      intro hh
      linarith [mul_nonneg hh hβ.le]
    rw [abs_of_neg (mul_neg_of_pos_of_neg ht pr)] at bound
    have H : t*row a (-t) n - s*row a (-s) n < 0 := by
      linarith [neg_abs_le (s*row a (-s) n)]
    rw [← identity] at H
    have gNeg : productRow a b x n < 0 := by
      apply lt_of_not_ge
      intro hh
      exact (not_lt_of_ge (mul_nonneg (sub_nonneg.mpr hst.le) hh)) H
    simpa using gNeg

#print axioms weighted_divided
#print axioms product_identity
#print axioms trig_row
#print axioms exterior_amplitude
#print axioms exterior_sample_sign
end DelannoySquare
