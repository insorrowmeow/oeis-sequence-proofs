import Cone

namespace Separated

def endEval (m : Bool) : V →ₗ[ℤ] ℤ := polarity m • (finish.comp (attach m))

set_option maxRecDepth 16000 in
theorem end_certificate : ∀ (m : Bool) (i j k : Fin 3),
    0 < endEval m (times (g i) (times (g j) (g k))) := by decide

theorem end_cone (m) {u v w} (hu : Positive u) (hv : Positive v) (hw : Positive w) :
    0 < endEval m (times u (times v w)) := by
  apply positive_eval ((endEval m).comp (times.flip (times v w))) _ hu
  intro i
  apply positive_eval (((endEval m).comp (times (g i))).comp (times.flip w)) _ hv
  intro j
  apply positive_eval (((endEval m).comp (times (g i))).comp (times (g j))) _ hw
  exact end_certificate m i j

/-! A terminal edge has length 3 + k. An edge to a new fork has length
8 + k. Each marked fork carries one additional pendant leaf. -/
inductive Branch
  | tip (k : ℕ)
  | join (marked : Bool) (k : ℕ) (left right : Branch)

def Branch.msg : Branch → V
  | .tip k => path (3+k) unit
  | .join m k u v => path (8+k) (attach m (times u.msg v.msg))

def Branch.sign : Branch → ℤ
  | .tip _ => 1
  | .join m _ u v => polarity m * u.sign * v.sign

theorem forkMap_apply (m : Bool) (u v : V) :
    forkMap m u v = polarity m • path 8 (attach m (times u v)) := rfl

theorem branch_cone (b : Branch) : Positive (b.sign • b.msg) := by
  induction b with
  | tip k =>
    change Positive ((1:ℤ) • path (3+k) unit)
    rw [one_smul,path_add,show path 3 unit = g 0 by decide]
    exact path_cone _ (.gen 0)
  | join m k u v hu hv =>
    have H := path_cone k (fork_cone m hu hv)
    rw [forkMap_apply] at H
    simpa only [Branch.sign, Branch.msg, path_add, map_smul, LinearMap.smul_apply, smul_smul,
      mul_assoc,mul_left_comm,mul_comm] using H

def rootValue (m : Bool) (u v w : Branch) : ℤ :=
  finish (attach m (times u.msg (times v.msg w.msg)))

theorem signed_value_positive (m : Bool) (u v w : Branch) :
    0 < (polarity m * u.sign * v.sign * w.sign) * rootValue m u v w := by
  have H := end_cone m (branch_cone u) (branch_cone v) (branch_cone w)
  simpa only [rootValue,endEval,LinearMap.smul_apply,LinearMap.comp_apply,map_smul,
    smul_smul,smul_eq_mul,mul_assoc,mul_left_comm,mul_comm] using H

def Branch.marks : Branch → ℕ
  | .tip _ => 0
  | .join m _ u v => m.toNat + u.marks + v.marks

theorem polarity_pow (m : Bool) : polarity m = (-1:ℤ)^m.toNat := by cases m <;> decide
theorem Branch.sign_pow (b : Branch) : b.sign = (-1:ℤ)^b.marks := by
  induction b with
  | tip => rfl
  | join m k u v hu hv => simp only [sign,marks,polarity_pow,hu,hv,pow_add]

theorem odd_marks_negative (m : Bool) (u v w : Branch)
    (odd : Odd (m.toNat+u.marks+v.marks+w.marks)) : rootValue m u v w < 0 := by
  have H := signed_value_positive m u v w
  rw [polarity_pow, u.sign_pow,v.sign_pow,w.sign_pow,← pow_add,← pow_add,← pow_add,
    odd.neg_one_pow,neg_one_mul] at H
  exact neg_pos.mp H

#print axioms odd_marks_negative
end Separated
