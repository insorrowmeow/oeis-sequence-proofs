import Std

namespace SmallOrders

/-- Fit x parts of size p and y parts of size q into bins of the given capacities. -/
def fits (p q : Nat) : List Nat → Nat → Nat → Bool
  | [], x, y => x == 0 && y == 0
  | w :: ws, x, y =>
    (List.range (min y (w / q) + 1)).any fun j =>
      (List.range (min x ((w-q*j) / p) + 1)).any fun i =>
        fits p q ws (x-i) (y-j)

/-- Distribute the two kinds of parts between bins, respecting each capacity. -/
inductive Allocation (p q : Nat) : List Nat → Nat → Nat → Prop
  | empty : Allocation p q [] 0 0
  | add {cap caps x y i j} : i*p+j*q ≤ cap → Allocation p q caps x y →
      Allocation p q (cap::caps) (i+x) (j+y)

theorem Allocation.fits_true {p q : Nat} (hp : 0 < p) (hq : 0 < q)
    {caps x y} (h : Allocation p q caps x y) : fits p q caps x y = true := by
  induction h with
  | empty => rfl
  | @add cap caps x y i j hc _ ih =>
    have hj : j ≤ cap / q := (Nat.le_div_iff_mul_le hq).2 (by omega)
    have hi : i ≤ (cap - q*j) / p := (Nat.le_div_iff_mul_le hp).2 (by rw [Nat.mul_comm q j]; omega)
    simp only [fits, List.any_eq_true, List.mem_range]
    refine ⟨j, by omega, i, by omega, ?_⟩
    rw [show i+x-i = x by omega, show j+y-j = y by omega]
    exact ih

structure TwoSizes where
  p : Nat
  x : Nat
  q : Nat
  y : Nat
  deriving Repr

/-- The centre has size p or q. Every other part has to fit on one branch. -/
def obstructs (w : TwoSizes) (a b c : Nat) : Bool :=
  let bins := [1, 2*a, 2*b, 2*c]
  let n := 2+2*(a+b+c)
  decide (w.p ≥ 2 ∧ w.q ≥ 2 ∧ w.x*w.p+w.y*w.q = n) &&
    (w.x == 0 || !(fits w.p w.q bins (w.x-1) w.y)) &&
    (w.y == 0 || !(fits w.p w.q bins w.x (w.y-1)))

/-- Index by half the orders of the three even branches. -/
def witness : Nat → Nat → Nat → TwoSizes
  | 1, 1, 3 => ⟨4, 3, 4, 0⟩
  | 1, 1, 4 => ⟨4, 1, 5, 2⟩
  | 1, 1, 5 => ⟨4, 4, 4, 0⟩
  | 1, 2, 4 => ⟨5, 2, 6, 1⟩
  | 1, 1, 6 => ⟨3, 6, 3, 0⟩
  | 1, 2, 5 => ⟨6, 3, 6, 0⟩
  | 1, 1, 7 => ⟨5, 4, 5, 0⟩
  | 1, 2, 6 => ⟨5, 4, 5, 0⟩
  | 1, 3, 5 => ⟨4, 5, 4, 0⟩
  | 2, 2, 5 => ⟨5, 4, 5, 0⟩
  | 1, 1, 8 => ⟨4, 3, 5, 2⟩
  | 1, 2, 7 => ⟨5, 2, 6, 2⟩
  | 1, 3, 6 => ⟨7, 2, 8, 1⟩
  | 2, 2, 6 => ⟨7, 2, 8, 1⟩
  | 1, 1, 9 => ⟨4, 6, 4, 0⟩
  | 1, 2, 8 => ⟨6, 4, 6, 0⟩
  | 1, 3, 7 => ⟨8, 3, 8, 0⟩
  | 1, 4, 6 => ⟨3, 8, 3, 0⟩
  | 2, 2, 7 => ⟨8, 3, 8, 0⟩
  | 2, 3, 6 => ⟨8, 3, 8, 0⟩
  | 1, 1, 10 => ⟨4, 4, 5, 2⟩
  | 1, 2, 9 => ⟨6, 2, 7, 2⟩
  | 1, 3, 8 => ⟨8, 1, 9, 2⟩
  | 1, 4, 7 => ⟨5, 4, 6, 1⟩
  | 2, 2, 8 => ⟨8, 1, 9, 2⟩
  | 2, 3, 7 => ⟨8, 1, 9, 2⟩
  | 1, 1, 11 => ⟨4, 7, 4, 0⟩
  | 1, 2, 10 => ⟨7, 4, 7, 0⟩
  | 1, 3, 9 => ⟨7, 4, 7, 0⟩
  | 1, 4, 8 => ⟨9, 2, 10, 1⟩
  | 1, 5, 7 => ⟨4, 7, 4, 0⟩
  | 2, 2, 9 => ⟨7, 4, 7, 0⟩
  | 2, 3, 8 => ⟨7, 4, 7, 0⟩
  | 2, 4, 7 => ⟨9, 2, 10, 1⟩
  | 3, 3, 7 => ⟨7, 4, 7, 0⟩
  | 1, 1, 12 => ⟨5, 6, 5, 0⟩
  | 1, 2, 11 => ⟨6, 5, 6, 0⟩
  | 1, 3, 10 => ⟨3, 10, 3, 0⟩
  | 1, 4, 9 => ⟨10, 3, 10, 0⟩
  | 1, 5, 8 => ⟨6, 5, 6, 0⟩
  | 2, 2, 10 => ⟨6, 5, 6, 0⟩
  | 2, 3, 9 => ⟨10, 3, 10, 0⟩
  | 2, 4, 8 => ⟨10, 3, 10, 0⟩
  | 3, 3, 8 => ⟨10, 3, 10, 0⟩
  | _, _, _ => ⟨0, 0, 0, 0⟩

def relevant (a b c : Nat) : Bool :=
  decide (0 < a ∧ a ≤ b ∧ b ≤ c ∧ 2 + 2*(a+b+c) < 32 ∧ 2*c ≥ 1+a+b+c)

private theorem finite_table : ∀ a b c : Fin 16,
    (relevant a b c = true → obstructs (witness a b c) a b c = true) := by decide

/-- Every admissible even triple below order 32 has an impossible connected
partition, with the obstruction explicitly computable from the triple. -/
theorem all_small_orders (a b c : Nat) (ha : 0 < a) (hab : a ≤ b) (hbc : b ≤ c)
    (hn : 2 + 2*(a+b+c) < 32) (hh : 2*c ≥ 1+a+b+c) :
    obstructs (witness a b c) a b c = true := by
  let i : Fin 16 := ⟨a, by omega⟩
  let j : Fin 16 := ⟨b, by omega⟩
  let k : Fin 16 := ⟨c, by omega⟩
  exact finite_table i j k (by simpa [relevant, i, j, k] using And.intro ha ⟨hab, hbc, hn, hh⟩)

#print axioms all_small_orders

/-- For every possible choice of the part containing the centre, fitting all
remaining parts on its branches is mathematically impossible. -/
theorem missing_partition (a b c : Nat) (ha : 0 < a) (hab : a ≤ b) (hbc : b ≤ c)
    (hn : 2 + 2*(a+b+c) < 32) (hh : 2*c ≥ 1+a+b+c) :
    ∃ w : TwoSizes, w.p ≥ 2 ∧ w.q ≥ 2 ∧ w.x*w.p+w.y*w.q = 2+2*(a+b+c) ∧
      (0 < w.x → ¬ Allocation w.p w.q [1,2*a,2*b,2*c] (w.x-1) w.y) ∧
      (0 < w.y → ¬ Allocation w.p w.q [1,2*a,2*b,2*c] w.x (w.y-1)) := by
  let w := witness a b c
  have h := all_small_orders a b c ha hab hbc hn hh
  change obstructs w a b c = true at h
  simp only [obstructs, Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true,
    beq_iff_eq, Bool.not_eq_true'] at h
  obtain ⟨⟨⟨hp, hq, hsum⟩, hx⟩, hy⟩ := h
  refine ⟨w, hp, hq, hsum, ?_, ?_⟩
  · intro pos alloc
    rcases hx with impossible | failed
    · omega
    · exact Bool.noConfusion (failed.symm.trans (alloc.fits_true (by omega) (by omega)))
  · intro pos alloc
    rcases hy with impossible | failed
    · omega
    · exact Bool.noConfusion (failed.symm.trans (alloc.fits_true (by omega) (by omega)))

#print axioms missing_partition
end SmallOrders
