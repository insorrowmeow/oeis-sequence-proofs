import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

namespace JacobiStirlingSampling

/-- Cross-multiplied comparison of sampling without replacement with i/k. -/
theorem joint_upper (i k s : ℕ) (hik : i ≤ k) :
    i.descFactorial s * k^s ≤ k.descFactorial s * i^s := by
  induction s with
  | zero => simp
  | succ s ih =>
    have step : (i - s)*k ≤ (k - s)*i := by
      by_cases h : s ≤ i
      · have h' : s ≤ k := h.trans hik
        have a := Nat.sub_add_cancel h
        have b := Nat.sub_add_cancel h'
        have c := Nat.mul_le_mul_left s hik
        nlinarith
      · simp [Nat.sub_eq_zero_of_le (Nat.le_of_not_ge h)]
    simp only [Nat.descFactorial_succ, pow_succ]
    calc
      _ = ((i-s)*k) * (i.descFactorial s*k^s) := by ring
      _ ≤ ((k-s)*i) * (k.descFactorial s*i^s) := Nat.mul_le_mul step ih
      _ = _ := by ring

/-- The collision (birthday) bound in a form also valid when s > i. -/
theorem collision (i s : ℕ) :
    2*(i : ℝ)*((i : ℝ)^s - (i.descFactorial s : ℝ)) ≤
      (s : ℝ)*((s : ℝ)-1)*(i : ℝ)^s := by
  induction s with
  | zero => simp
  | succ s ih =>
    have hsub : (i : ℝ) - (s : ℝ) ≤ ((i-s : ℕ) : ℝ) := by
      by_cases h : s ≤ i
      · rw [Nat.cast_sub h]
      · have hs : i ≤ s := by omega
        rw [Nat.sub_eq_zero_of_le hs, Nat.cast_zero]
        exact sub_nonpos.mpr (by exact_mod_cast hs)
    have hpow : (i.descFactorial s : ℝ) ≤ (i : ℝ)^s := by
      exact_mod_cast Nat.descFactorial_le_pow i s
    have a := mul_le_mul_of_nonneg_left ih (Nat.cast_nonneg (α := ℝ) i)
    have b := mul_le_mul_of_nonneg_right hsub (show 0 ≤ 2*(i : ℝ)*(i.descFactorial s : ℝ) by positivity)
    have c := mul_le_mul_of_nonneg_left hpow (show 0 ≤ 2*(i : ℝ)*(s : ℝ) by positivity)
    simp only [Nat.descFactorial_succ, Nat.cast_mul, Nat.cast_succ, pow_succ]
    linarith only [a,b,c]

#print axioms joint_upper
#print axioms collision
end JacobiStirlingSampling
