import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

namespace IndependenceThreshold

theorem beta_numerator (v : ℤ) :
    9*(v-4)*(v-3)-12*(v-1)*(v-3)+6*(v-1)^2 = 3*(v^2-9*v+26) := by ring

theorem three_class_margin (w : ℤ) (hw : 0 ≤ w) :
    0 < 16*((w+8)-6)*((w+8)-5)*((w+8)-4)*((w+8)-3) -
      (w+8)*(w+8+2)*((w+8)^2-9*(w+8)+26) := by
  have e : 16*((w+8)-6)*((w+8)-5)*((w+8)-4)*((w+8)-3) -
      (w+8)*(w+8+2)*((w+8)^2-9*(w+8)+26)
      = 15*w^4+199*w^3+912*w^2+1580*w+480 := by ring
  rw [e]
  positivity

theorem four_class_margin (w : ℤ) (hw : 0 ≤ w) :
    0 < 12*((w+6)-4)*((w+6)-3) - (w+6)*(w+6+2) := by
  have e : 12*((w+6)-4)*((w+6)-3) - (w+6)*(w+6+2)
      = 11*w^2+46*w+24 := by ring
  rw [e]
  positivity

#print axioms beta_numerator
#print axioms three_class_margin
#print axioms four_class_margin

end IndependenceThreshold
