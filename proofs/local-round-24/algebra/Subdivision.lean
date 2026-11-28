import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-! Integer identities for the two types of terminal weights of a path.
The weighted-path reduction and formal coefficient extraction are in Subdivision.md. -/
namespace Subdivision

/-- The two-part extraction has one contribution when no edge cuts off q vertices. -/
theorem missing_two_part (n q : ℤ) (hn : 0 < n) :
    -n*1 + (n-q)*0 = -n ∧ -n < 0 := by constructor <;> omega

theorem unequal_scaled (q : ℤ) :
    (q+1)*(q-1)^2 + (1-q)*q*(q-1) - q*(q-1) = -(q-1) ∧
    q*(q-1)-q*(q-1)=0 := by constructor <;> ring

theorem equal_extraction (q b : ℤ) :
    b*(3*(q-1)^2 + 2*(q-1)*(1-2*q) + q^2-2*q) - q*(2*(q-1)-2*q)
      = (1-2*q)*b+2*q := by ring

theorem unequal_negative (q : ℕ) (b : ℤ) (hq : 2 ≤ q) (hb : 0 < b) :
    -((q : ℤ)-1)^(q-1)*b < 0 := by
  have hr : (0 : ℤ) < (q : ℤ)-1 := by omega
  exact mul_neg_of_neg_of_pos (neg_neg_of_pos (pow_pos hr _)) hb

theorem equal_negative (q b : ℤ) (hq : 2 ≤ q) (hb : q+1 ≤ b) :
    (1-2*q)*b+2*q < 0 := by
  nlinarith [mul_nonneg (show 0 ≤ 2*q-1 by omega) (show 0 ≤ b-2 by omega)]

#print axioms unequal_scaled
#print axioms equal_extraction
#print axioms unequal_negative
#print axioms equal_negative

end Subdivision
