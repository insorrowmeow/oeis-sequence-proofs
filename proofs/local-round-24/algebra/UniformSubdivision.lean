import Std

/-! Exact sums over ordered compositions, using only Lean's standard library.
The parts store their lengths minus one. `cut` inserts a first part of length
one, and `grow` adds one to the first part. These are the two disjoint ways
to build a composition of `n+2` from a composition of `n+1`.
The geometric identification of allowed cuts of the tree is in Subdivision.md. -/
namespace UniformSubdivision

inductive Composition : Nat → Type where
  | one : Composition 0
  | cut {n} : Composition n → Composition (n+1)
  | grow {n} : Composition n → Composition (n+1)

def firstExtra {n} : Composition n → Nat
  | .one => 0
  | .cut _ => 0
  | .grow c => firstExtra c + 1

def otherExtras {n} : Composition n → List Nat
  | .one => []
  | .cut c => firstExtra c :: otherExtras c
  | .grow c => otherExtras c

def tailLength : List Nat → Nat
  | [] => 0
  | j::js => (j+1) + tailLength js

/-- The underlying positive parts of `Composition n` sum to `n+1`. -/
theorem length_of_parts {n} (c : Composition n) :
    firstExtra c + 1 + tailLength (otherExtras c) = n+1 := by
  induction c with
  | one => rfl
  | cut c ih => simp only [firstExtra, otherExtras, tailLength]; omega
  | grow c ih => simp only [firstExtra, otherExtras]; omega

def block (q : Int) (extra : Nat) : Int := q * (-1)^extra

def blocksProduct (q : Int) : List Nat → Int
  | [] => 1
  | j::js => block q j * blocksProduct q js

def weight (q : Int) {n} (c : Composition n) : Int :=
  block q (firstExtra c) * blocksProduct q (otherExtras c)

@[simp] theorem weight_cut (q : Int) {n} (c : Composition n) :
    weight q (.cut c) = q * weight q c := by
  simp [weight, firstExtra, otherExtras, block, blocksProduct]

@[simp] theorem weight_grow (q : Int) {n} (c : Composition n) :
    weight q (.grow c) = -weight q c := by
  simp [weight, firstExtra, otherExtras, block, Int.pow_succ, Int.mul_neg, Int.neg_mul]

def compositionSum : (n : Nat) → (Composition n → Int) → Int
  | 0, f => f .one
  | n+1, f => compositionSum n (fun c => f (.cut c)) +
              compositionSum n (fun c => f (.grow c))

theorem sum_scale (n : Nat) (a : Int) (f : Composition n → Int) :
    compositionSum n (fun c => a * f c) = a * compositionSum n f := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [compositionSum, ih, Int.mul_add]

theorem sum_neg (n : Nat) (f : Composition n → Int) :
    compositionSum n (fun c => -f c) = -(compositionSum n f) := by
  simpa using sum_scale n (-1) f

theorem sum_zero (n : Nat) : compositionSum n (fun _ => 0) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [compositionSum, ih]

def P (q : Int) : Nat → Int
  | 0 => 1
  | n+1 => compositionSum n (weight q)

@[simp] theorem P_zero (q : Int) : P q 0 = 1 := rfl

private theorem factor (q x : Int) : q*x + -x = x*(q-1) := by
  rw [Int.mul_sub, Int.mul_one, Int.mul_comm x q]
  omega

theorem all_compositions (q : Int) (n : Nat) : P q (n+1) = q*(q-1)^n := by
  change compositionSum n (weight q) = _
  induction n with
  | zero => simp [compositionSum, weight, block, firstExtra, otherExtras, blocksProduct]
  | succ n ih =>
    simp only [compositionSum, weight_cut, weight_grow, sum_scale, sum_neg, ih]
    rw [Int.pow_succ, ← Int.mul_assoc q ((q-1)^n) (q-1)]
    exact factor q _

/-- Sum over compositions of `n+1` whose first part has length at least two. -/
def restricted (q : Int) (n : Nat) : Int :=
  compositionSum n (fun c => if firstExtra c = 0 then 0 else weight q c)

theorem restricted_exact (q : Int) (n : Nat) :
    restricted q (n+1) = -(q*(q-1)^n) := by
  unfold restricted
  simp only [compositionSum, firstExtra, Nat.succ_ne_zero, if_false, if_true,
             weight_grow, sum_neg, sum_zero, Int.zero_add]
  exact congrArg Neg.neg (all_compositions q n)

theorem restricted_difference (q : Int) (n : Nat) :
    restricted q (n+1) = P q (n+2) - q*P q (n+1) := by
  rw [restricted_exact, all_compositions, all_compositions, Int.pow_succ,
      ← Int.mul_assoc q ((q-1)^n) (q-1), ← factor]
  omega

theorem restricted_negative (q : Int) (hq : 2 ≤ q) (n : Nat) :
    restricted q (n+1) < 0 := by
  rw [restricted_exact]
  have pos : 0 < q * (q-1)^n := Int.mul_pos (by omega) (Int.pow_pos (by omega))
  omega

#print axioms all_compositions
#print axioms restricted_exact
#print axioms restricted_difference
#print axioms restricted_negative

end UniformSubdivision
