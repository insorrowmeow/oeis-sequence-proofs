import Jet
import Mathlib.Data.Nat.Choose.Basic

/-! An integer Laguerre certificate for the rank-two parallel-class
sizes (3,561,600). The closed coefficient formula is stated using the
standard binomial coefficient. The evaluator updates five binomial
coefficients per degree by exact division. -/
namespace FerroniCertificate.Example1164
open FerroniCertificate

def correction : ℕ → ℕ
  | 1 => 6
  | 2 => 4*1165-15
  | 3 => 1161*1160/2
  | _ => 0

/-- Expanded finite sum for the parallel class of size three. The
term indexed by i=0 is zero since the first lower index is k+1. -/
theorem correction_eq (k : ℕ) :
    correction (k+1) =
      Nat.choose 1 (k+1) * Nat.choose 1163 k +
      Nat.choose 2 (k+1) * Nat.choose 1162 k +
      Nat.choose 3 (k+1) * Nat.choose 1161 k := by
  rcases k with _|(_|(_|k))
  · simp [correction,Nat.choose_one_right]
  · simp [correction,Nat.choose_one_right,Nat.choose_two_right]
  · simp [correction,Nat.choose_two_right,Nat.choose_eq_zero_of_lt (show 1 < 3 by decide)]
  · have h₁ : 1 < k+1+1+1+1 := by omega
    have h₂ : 2 < k+1+1+1+1 := by omega
    have h₃ : 3 < k+1+1+1+1 := by omega
    simp [correction,Nat.choose_eq_zero_of_lt h₁,Nat.choose_eq_zero_of_lt h₂,
      Nat.choose_eq_zero_of_lt h₃]

def coefficient : ℕ → ℤ
  | 0 => 1
  | k+1 =>
    ((Nat.choose 564 (k+1) * Nat.choose 601 (k+1) + Nat.choose 563 (k+1) * Nat.choose 601 k +
      Nat.choose 562 (k+1) * Nat.choose 602 k : ℕ) : ℤ) - correction (k+1)

def binStep (n k b : ℕ) := b*(n-k)/(k+1)

theorem binStep_choose (n k : ℕ) : binStep n k (n.choose k) = n.choose (k+1) := by
  unfold binStep
  rw [← Nat.choose_succ_right_eq, Nat.mul_div_cancel _ (Nat.succ_pos _)]

structure Row where
  left₀ : ℕ
  right₀ : ℕ
  left₁ : ℕ
  left₂ : ℕ
  right₁ : ℕ

def row (k : ℕ) : Row :=
  ⟨Nat.choose 564 k, Nat.choose 601 k, Nat.choose 563 k, Nat.choose 562 k, Nat.choose 602 k⟩

def advance (k : ℕ) (s : Row) : Row :=
  ⟨binStep 564 k s.left₀, binStep 601 k s.right₀, binStep 563 k s.left₁,
   binStep 562 k s.left₂, binStep 602 k s.right₁⟩

theorem advance_row (k : ℕ) : advance k (row k) = row (k+1) := by
  simp [advance,row,binStep_choose]

def positiveDegrees : ℕ → ℕ → Row → List ℤ
  | 0, _, _ => []
  | n+1, k, s =>
    let t := advance k s
    let value : ℤ :=
      ((t.left₀*t.right₀ + t.left₁*s.right₀ + t.left₂*s.right₁ : ℕ) : ℤ)
        - correction (k+1)
    value :: positiveDegrees n (k+1) t

theorem positiveDegrees_eq (n k : ℕ) :
    positiveDegrees n k (row k) = (List.range' (k+1) n).map coefficient := by
  induction n generalizing k with
  | zero => rfl
  | succ n ih =>
    simp only [positiveDegrees,advance_row,List.range'_succ,List.map_cons,ih]
    rfl

def coeffs : List ℤ := 1 :: positiveDegrees 564 0 ⟨1,1,1,1,1⟩

theorem coeffs_eq : coeffs = (List.range' 0 565).map coefficient := by
  have h : row 0 = ⟨1,1,1,1,1⟩ := by simp [row]
  rw [coeffs,← h,positiveDegrees_eq]
  rw [show 565=564+1 by decide,List.range'_succ,List.map_cons]
  rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem certificate_negative : lagValue coeffs (-661) < 0 := by decide

theorem explicit_polynomial_not_realRooted :
    ¬ RealRooted (ofCoeffs ((List.range' 0 565).map coefficient)) := by
  rw [← coeffs_eq]
  exact not_realRooted_of_negative_jet coeffs (-661) certificate_negative

#print axioms explicit_polynomial_not_realRooted
end FerroniCertificate.Example1164
