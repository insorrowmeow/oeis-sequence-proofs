import Laguerre

/-! Exact integer evaluation of a real polynomial and its first two
derivatives. Coefficient lists are in increasing degree order. -/
namespace FerroniCertificate

open Polynomial

noncomputable def ofCoeffs : List ℤ → ℝ[X]
  | [] => 0
  | a :: cs => C (a : ℝ) + X * ofCoeffs cs

def jet (cs : List ℤ) (x : ℤ) : ℤ × ℤ × ℤ :=
  match cs with
  | [] => (0, 0, 0)
  | a :: rest =>
    let v := jet rest x
    (a + x * v.1, v.1 + x * v.2.1, 2 * v.2.1 + x * v.2.2)

def lagValue (cs : List ℤ) (x : ℤ) : ℤ :=
  let v := jet cs x
  v.2.1 ^ 2 - v.1 * v.2.2

theorem jet_correct (cs : List ℤ) (x : ℤ) :
    ((jet cs x).1 : ℝ) = (ofCoeffs cs).eval (x : ℝ) ∧
    ((jet cs x).2.1 : ℝ) = (ofCoeffs cs).derivative.eval (x : ℝ) ∧
    ((jet cs x).2.2 : ℝ) = (ofCoeffs cs).derivative.derivative.eval (x : ℝ) := by
  induction cs with
  | nil => simp [jet,ofCoeffs]
  | cons a cs h =>
    obtain ⟨h₀,h₁,h₂⟩ := h
    simp [jet,ofCoeffs,derivative_mul, h₀,h₁,h₂]
    all_goals ring

theorem lagValue_correct (cs : List ℤ) (x : ℤ) :
    (lagValue cs x : ℝ) = laguerre (ofCoeffs cs) (x : ℝ) := by
  obtain ⟨h₀,h₁,h₂⟩ := jet_correct cs x
  simp [lagValue,laguerre,h₀,h₁,h₂]

theorem not_realRooted_of_negative_jet (cs : List ℤ) (x : ℤ) (h : lagValue cs x < 0) :
    ¬ RealRooted (ofCoeffs cs) := by
  intro hr
  have s := laguerre_nonneg hr (x : ℝ)
  rw [← lagValue_correct] at s
  exact (not_lt_of_ge (show (0 : ℝ) ≤ lagValue cs x from s)) (by exact_mod_cast h)

def weightedCoeffs (n : ℕ) : List ℤ → List ℤ
  | [] => []
  | a::cs => (n*a) :: weightedCoeffs (n+1) cs

def diff (cs : List ℤ) : List ℤ := weightedCoeffs 1 cs.tail

theorem ofCoeffs_weighted (cs : List ℤ) (n : ℕ) :
    ofCoeffs (weightedCoeffs n cs) =
    C (n : ℝ) * ofCoeffs cs + X * (ofCoeffs cs).derivative := by
  induction cs generalizing n with
  | nil => simp [ofCoeffs,weightedCoeffs]
  | cons a cs h =>
    simp [weightedCoeffs,ofCoeffs,h,derivative_mul]
    ring

theorem ofCoeffs_diff (cs : List ℤ) :
    ofCoeffs (diff cs) = (ofCoeffs cs).derivative := by
  cases cs with
  | nil => simp [diff,ofCoeffs,weightedCoeffs]
  | cons a cs => simp [diff,ofCoeffs,ofCoeffs_weighted,derivative_mul]

theorem ofCoeffs_iterate_diff (cs : List ℤ) (k : ℕ) :
    ofCoeffs (diff^[k] cs) = derivative^[k] (ofCoeffs cs) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [Function.iterate_succ_apply',Function.iterate_succ_apply',ofCoeffs_diff,ih]

theorem not_realRooted_of_derivative_jet (cs : List ℤ) (k : ℕ) (x : ℤ)
    (h : lagValue (diff^[k] cs) x < 0) : ¬ RealRooted (ofCoeffs cs) := by
  intro hr
  apply not_realRooted_of_negative_jet _ x h
  rw [ofCoeffs_iterate_diff]
  exact realRooted_iterate hr k

#print axioms not_realRooted_of_negative_jet
end FerroniCertificate
