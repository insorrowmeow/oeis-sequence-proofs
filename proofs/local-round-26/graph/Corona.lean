import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Analysis.Calculus.LocalExtr.Polynomial
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Tactic.ComputeDegree
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace CoronaCounterexample
open Polynomial

def edges : List (ℕ × ℕ) :=
  [(0,2), (1,2), (1,3), (0,4), (1,4), (3,4),
   (4,5), (2,6), (0,7), (1,7), (2,7), (3,7)]

def adjacent (i j : Fin 8) : Bool :=
  edges.contains (min i.val j.val, max i.val j.val)

def H : SimpleGraph (Fin 8) where
  Adj i j := adjacent i j = true
  symm i j := by simp [adjacent, min_comm, max_comm]
  loopless := by change ∀ i : Fin 8, ¬ adjacent i i = true; decide

instance : DecidableRel H.Adj := fun i j => inferInstanceAs (Decidable (adjacent i j = true))

def counts {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj] : List ℕ :=
  (List.range (n+1)).map fun k => (G.indepSetFinset k).card

noncomputable def horner : List ℕ → ℝ[X]
  | [] => 0
  | a :: rest => (a : ℝ[X]) + X * horner rest

noncomputable def independence {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj] :=
  horner (counts G)

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem count_subsets : counts H = [1,8,16,10,2,0,0,0,0] := by decide

noncomputable def f : ℝ[X] := 1 + 8*X + 16*X^2 + 10*X^3 + 2*X^4
noncomputable def g : ℝ[X] := 1 + 2*X*(X+2)^2

theorem graph_polynomial : independence H = f := by
  rw [independence,count_subsets]
  norm_num [horner,f]
  ring

private noncomputable def lag (p : ℝ[X]) (x : ℝ) :=
  p.derivative.eval x ^ 2 - p.eval x * p.derivative.derivative.eval x

private theorem lag_mul (p q : ℝ[X]) (x : ℝ) :
    lag (p*q) x = (q.eval x)^2 * lag p x + (p.eval x)^2 * lag q x := by
  simp only [lag, derivative_mul, derivative_add, eval_mul, eval_add]
  ring

private theorem lag_nonneg {p : ℝ[X]} (h : p.Splits (RingHom.id ℝ)) (x : ℝ) :
    0 ≤ lag p x := by
  have hp (s : Multiset ℝ) : 0 ≤ lag ((s.map fun a => (X : ℝ[X])-C a).prod) x := by
    induction s using Multiset.induction_on with
    | empty => simp [lag]
    | cons a s ih =>
      simp only [Multiset.map_cons, Multiset.prod_cons, lag_mul]
      have hlin : lag (X-C a) x = 1 := by simp [lag]
      rw [hlin]
      positivity
  rw [eq_prod_roots_of_splits_id h,lag_mul]
  have hc : lag (C p.leadingCoeff) x = 0 := by simp [lag]
  rw [hc, mul_zero, zero_add]
  exact mul_nonneg (sq_nonneg _) (hp _)

theorem f_fails : ¬f.Splits (RingHom.id ℝ) := by
  intro h
  have hn := lag_nonneg h (-2)
  norm_num [lag,f,derivative_add,derivative_mul,derivative_pow] at hn

private theorem eval_g (x : ℝ) : g.eval x = 1 + 2*x*(x+2)^2 := by simp [g]

theorem g_splits : g.Splits (RingHom.id ℝ) := by
  classical
  have hg : g ≠ 0 := by
    intro h
    have := eval_g 0
    rw [h] at this
    norm_num at this
  have pos01 := intermediate_value_Ioo (f := fun x : ℝ => g.eval x)
    (show (-3 : ℝ) ≤ -2 by norm_num) g.continuous.continuousOn
  have pos12 := intermediate_value_Ioo' (f := fun x : ℝ => g.eval x)
    (show (-2 : ℝ) ≤ -1 by norm_num) g.continuous.continuousOn
  have pos23 := intermediate_value_Ioo (f := fun x : ℝ => g.eval x)
    (show (-1 : ℝ) ≤ 0 by norm_num) g.continuous.continuousOn
  obtain ⟨a,ha,za⟩ := pos01 (show (0:ℝ) ∈ Set.Ioo (g.eval (-3)) (g.eval (-2)) by
    norm_num [eval_g,Set.mem_Ioo])
  obtain ⟨b,hb,zb⟩ := pos12 (show (0:ℝ) ∈ Set.Ioo (g.eval (-1)) (g.eval (-2)) by
    norm_num [eval_g,Set.mem_Ioo])
  obtain ⟨c,hc,zc⟩ := pos23 (show (0:ℝ) ∈ Set.Ioo (g.eval (-1)) (g.eval 0) by
    norm_num [eval_g,Set.mem_Ioo])
  have hab := ha.2.trans hb.1
  have hbc := hb.2.trans hc.1
  have hset : ({a,b,c} : Finset ℝ) ⊆ g.roots.toFinset := by
    intro x hx
    simp only [Finset.mem_insert, Finset.mem_singleton] at hx
    rw [Multiset.mem_toFinset,mem_roots hg]
    rcases hx with rfl | rfl | rfl
    · exact za
    · exact zb
    · exact zc
  have hs := Finset.card_le_card hset
  have size : ({a,b,c} : Finset ℝ).card = 3 := by
    simp [hab.ne,hbc.ne,(hab.trans hbc).ne]
  rw [size] at hs
  have hd : g.natDegree ≤ 3 := by unfold g; compute_degree
  apply splits_iff_card_roots.mpr
  exact le_antisymm (card_roots' g) (hd.trans (hs.trans g.roots.toFinset_card_le))

theorem counterexample :
    (independence H + X).Splits (RingHom.id ℝ) ∧
    ¬(independence H).Splits (RingHom.id ℝ) := by
  rw [graph_polynomial]
  refine ⟨?_, f_fails⟩
  have hfac : f + X = (X - C (-1)) * g := by simp [f,g]; ring
  rw [hfac]
  exact splits_mul _ (splits_X_sub_C _) g_splits

#print axioms counterexample

/-- A sparser minimal example: a triangle, a path, and two leaves. -/
def sparseEdges : List (ℕ × ℕ) :=
  [(4,5),(5,7),(4,7),(3,7),(2,3),(2,6),(0,6),(1,6)]

def sparseAdjacent (i j : Fin 8) : Bool :=
  sparseEdges.contains (min i.val j.val, max i.val j.val)

def S : SimpleGraph (Fin 8) where
  Adj i j := sparseAdjacent i j = true
  symm i j := by simp [sparseAdjacent, min_comm, max_comm]
  loopless := by change ∀ i : Fin 8, ¬ sparseAdjacent i i = true; decide

instance : DecidableRel S.Adj := fun i j => inferInstanceAs (Decidable (sparseAdjacent i j = true))

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem sparse_counts : counts S = [1,8,20,17,5,0,0,0,0] := by decide

noncomputable def p : ℝ[X] := 1+8*X+20*X^2+17*X^3+5*X^4

theorem sparse_polynomial : independence S = p := by
  rw [independence,sparse_counts]
  norm_num [horner,p]
  ring

theorem sparse_counterexample :
    (independence S + X).Splits (RingHom.id ℝ) ∧
    ¬(independence S).Splits (RingHom.id ℝ) := by
  rw [sparse_polynomial]
  constructor
  · let a : ℝ := (7+Real.sqrt 29)/2
    let b : ℝ := (7-Real.sqrt 29)/2
    have hs : a+b=7 := by dsimp [a,b]; ring
    have hp : a*b=5 := by
      dsimp [a,b]
      nlinarith [Real.sq_sqrt (show 0 ≤ (29:ℝ) by norm_num)]
    have fac : p+X = (X - C (-1))^2 * ((C a*X+1)*(C b*X+1)) := by
      apply Polynomial.funext
      intro x
      simp [p]
      calc
        _ = (x+1)^2*(1+7*x+5*x^2) := by ring
        _ = (x+1)^2*(1+(a+b)*x+(a*b)*x^2) := by rw [hs,hp]
        _ = _ := by ring
    have linear (u : ℝ) : (C u*X+1).Splits (RingHom.id ℝ) :=
      splits_of_natDegree_le_one _ (by compute_degree)
    rw [fac]
    exact splits_mul _ (splits_pow _ (splits_X_sub_C _) _) (splits_mul _ (linear _) (linear _))
  · intro h
    have hn := lag_nonneg h (-(3/2))
    norm_num [lag,p,derivative_add,derivative_mul,derivative_pow] at hn

theorem conjecture_6_2_false :
    ¬ (∀ (n : ℕ) (G : SimpleGraph (Fin n)) [DecidableRel G.Adj],
      (independence G + X).Splits (RingHom.id ℝ) → (independence G).Splits (RingHom.id ℝ)) :=
  fun h => sparse_counterexample.2 (h 8 S sparse_counterexample.1)

#print axioms conjecture_6_2_false
end CoronaCounterexample
