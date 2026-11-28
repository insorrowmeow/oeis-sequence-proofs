import Mathlib.Tactic.Ring

/-! First-order proper-colouring transfer at the alphabet (1,-1,t).
The first two colours have arbitrary constant and linear terms. The
third root colour includes the factor t and hence has zero constant term.
-/

namespace TreeBridge

structure State where
  plus : ℤ
  minus : ℤ
  dplus : ℤ
  dminus : ℤ
  dthird : ℤ

/-- Glue a fresh vertex to the old root and make it the new root.
Its colour must differ from the old root colour. -/
def step (s : State) : State :=
  ⟨s.minus, -s.plus, s.dminus + s.dthird,
   -(s.dplus + s.dthird), s.plus + s.minus⟩

/-- Linear coefficient when the two roots are joined by an edge, summing
over the six compatible ordered pairs of root colours. -/
def joined (a b : State) : ℤ :=
    a.dplus * b.minus + a.plus * (b.dminus + b.dthird)
    + a.dminus * b.plus + a.minus * (b.dplus + b.dthird)
    + a.dthird * (b.plus + b.minus)

def direction (a b : State) : ℤ := a.plus * b.plus - a.minus * b.minus

theorem pair_step (a b : State) :
    joined (step (step a)) b = -joined a b - 2 * direction a b := by
  unfold joined step direction
  ring

theorem pair_direction (a b : State) :
    direction (step (step a)) b = - direction a b := by
  unfold direction step
  ring

def pairs : ℕ → State → State
  | 0, a => a
  | n+1, a => pairs n (step (step a))

/-- Insert 2k vertices on the edge between the two roots. -/
theorem bridge_affine (k : ℕ) (a b : State) :
    joined (pairs k a) b =
      (-1 : ℤ)^k * (joined a b + 2 * (k : ℤ) * direction a b) := by
  induction k generalizing a with
  | zero => simp [pairs]
  | succ k ih =>
    rw [pairs, ih, pair_step, pair_direction, pow_succ, Nat.cast_succ]
    ring

theorem negative_slope (base : ℤ) (k : ℕ) (h : base < 4*(k : ℤ)) :
    base + (k : ℤ) * (-4) < 0 := by omega

#print axioms bridge_affine

end TreeBridge
