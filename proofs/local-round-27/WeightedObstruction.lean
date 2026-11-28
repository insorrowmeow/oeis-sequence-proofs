import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Analysis.Calculus.LocalExtr.Polynomial
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! A counterexample to the arbitrary nonnegative weights strengthening of the
Jacobi–Stirling real-rootedness conjecture. The fixed-set polynomials are
specified by the insertion recurrence of Ma et al., equations (8) and (9). -/

namespace JacobiStirlingWeighted
open Polynomial

noncomputable def horner : List ℤ → ℝ[X]
  | [] => 0
  | a :: cs => C (a : ℝ) + X * horner cs

noncomputable def D (m : ℕ) (p : ℝ[X]) : ℝ[X] :=
  (1 + C (m : ℝ) * X) * p + X * (1-X) * p.derivative

/-- The previous coefficient contributes `carry` to the current slot. -/
def insertAux (m : ℤ) (j : ℕ) (carry : ℤ) : List ℤ → List ℤ
  | [] => [carry]
  | a :: cs => (carry + ((j : ℤ)+1)*a) ::
      insertAux m (j+1) ((m-j)*a) cs

private theorem insertAux_correct (m : ℤ) (j : ℕ) (carry : ℤ) (cs : List ℤ) :
    horner (insertAux m j carry cs) =
      C (carry : ℝ) + (C ((j : ℝ)+1) + C ((m : ℝ)-j)*X) * horner cs +
        X*(1-X)*(horner cs).derivative := by
  induction cs generalizing j carry with
  | nil => simp [insertAux,horner]
  | cons a cs ih =>
    simp [insertAux,horner,ih,derivative_mul]
    ring

private theorem insert_correct (m : ℕ) (cs : List ℤ) :
    horner (insertAux m 0 0 cs) = D m (horner cs) := by
  simpa [D] using insertAux_correct (m : ℤ) 0 0 cs

/-- `true` means the barred letter at this level is deleted. -/
noncomputable def insertAll : List Bool → ℕ → ℝ[X] → ℝ[X]
  | [], _, p => p
  | true :: rest, m, p => insertAll rest (m+2) (D m p)
  | false :: rest, m, p => insertAll rest (m+3) (D (m+1) (D m p))

def coeffs : List Bool → ℕ → List ℤ → List ℤ
  | [], _, cs => cs
  | true :: rest, m, cs => coeffs rest (m+2) (insertAux m 0 0 cs)
  | false :: rest, m, cs =>
      coeffs rest (m+3) (insertAux (m+1 : ℕ) 0 0 (insertAux m 0 0 cs))

theorem coeffs_correct (ds : List Bool) (m : ℕ) (cs : List ℤ) :
    horner (coeffs ds m cs) = insertAll ds m (horner cs) := by
  induction ds generalizing m cs with
  | nil => rfl
  | cons b ds ih =>
    cases b <;> simp only [coeffs,insertAll,ih,insert_correct]

def deletions (k : ℕ) (S : List ℕ) : List Bool :=
  (List.range k).map fun j => S.contains (j+1)

noncomputable def fixed (k : ℕ) (S : List ℕ) : ℝ[X] :=
  insertAll (deletions k S) 0 1

def firstSeven : List ℕ := [1,2,3,4,5,6,7]
def lastSeven : List ℕ := [7,8,9,10,11,12,13]

def jet (cs : List ℤ) (x : ℚ) : ℚ × ℚ × ℚ :=
  match cs with
  | [] => (0,0,0)
  | a :: rest =>
    let v := jet rest x
    (a+x*v.1, v.1+x*v.2.1, 2*v.2.1+x*v.2.2)

private theorem jet_correct (cs : List ℤ) (x : ℚ) :
    ((jet cs x).1 : ℝ) = (horner cs).eval (x : ℝ) ∧
    ((jet cs x).2.1 : ℝ) = (horner cs).derivative.eval (x : ℝ) ∧
    ((jet cs x).2.2 : ℝ) = (horner cs).derivative.derivative.eval (x : ℝ) := by
  induction cs with
  | nil => simp [jet,horner]
  | cons a cs h =>
    obtain ⟨h₀,h₁,h₂⟩ := h
    simp [jet,horner,derivative_mul,h₀,h₁,h₂]
    all_goals ring

private noncomputable def lag (p : ℝ[X]) (x : ℝ) :=
  p.derivative.eval x ^ 2 - p.eval x * p.derivative.derivative.eval x

private theorem lag_mul (p q : ℝ[X]) (x : ℝ) :
    lag (p*q) x = (q.eval x)^2 * lag p x + (p.eval x)^2 * lag q x := by
  simp only [lag,derivative_mul,derivative_add,eval_mul,eval_add]
  ring

private theorem lag_nonneg {p : ℝ[X]} (h : p.Splits (RingHom.id ℝ)) (x : ℝ) :
    0 ≤ lag p x := by
  have hp (s : Multiset ℝ) : 0 ≤ lag ((s.map fun a => (X : ℝ[X])-C a).prod) x := by
    induction s using Multiset.induction_on with
    | empty => simp [lag]
    | cons a s ih =>
      simp only [Multiset.map_cons,Multiset.prod_cons,lag_mul]
      have hlin : lag (X-C a) x = 1 := by simp [lag]
      rw [hlin]
      positivity
  rw [eq_prod_roots_of_splits_id h,lag_mul]
  have hc : lag (C p.leadingCoeff) x = 0 := by simp [lag]
  rw [hc,mul_zero,zero_add]
  exact mul_nonneg (sq_nonneg _) (hp _)

private theorem fixed_jet (S : List ℕ) (x a b c : ℚ)
    (h : jet (coeffs (deletions 13 S) 0 [1]) x = (a,b,c)) :
    (fixed 13 S).eval (x : ℝ) = (a : ℝ) ∧
    (fixed 13 S).derivative.eval (x : ℝ) = (b : ℝ) ∧
    (fixed 13 S).derivative.derivative.eval (x : ℝ) = (c : ℝ) := by
  have hj := jet_correct (coeffs (deletions 13 S) 0 [1]) x
  rw [h,coeffs_correct] at hj
  simpa [fixed,horner,eq_comm] using hj

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem weighted_obstruction :
    ¬(fixed 13 firstSeven + C (149 : ℝ) * fixed 13 lastSeven).Splits (RingHom.id ℝ) := by
  intro hs
  have hn := lag_nonneg hs (-8)
  obtain ⟨f₀,f₁,f₂⟩ := fixed_jet firstSeven (-8)
    2076599270784134002604583016737 (-1652769642866635504860004709244)
    (-4142822962977956228409321543018) (by decide +kernel)
  obtain ⟨g₀,g₁,g₂⟩ := fixed_jet lastSeven (-8)
    (-14014971897593038796746773423) 11305476021388506263524371726
    20466643760848604139872317722 (by decide +kernel)
  norm_num at f₀ f₁ f₂ g₀ g₁ g₂
  norm_num [lag,derivative_mul,f₀,f₁,f₂,g₀,g₁,g₂] at hn

#print axioms weighted_obstruction

private def weightedLagValue (k : ℕ) (s t : List ℕ) (w x : ℚ) : ℚ :=
  let f := jet (coeffs (deletions k s) 0 [1]) x
  let g := jet (coeffs (deletions k t) 0 [1]) x
  (f.2.1+w*g.2.1)^2 - (f.1+w*g.1)*(f.2.2+w*g.2.2)

private theorem weightedLagValue_correct (k : ℕ) (s t : List ℕ) (w x : ℚ) :
    (weightedLagValue k s t w x : ℝ) =
      lag (fixed k s + C (w : ℝ) * fixed k t) (x : ℝ) := by
  have hf := jet_correct (coeffs (deletions k s) 0 [1]) x
  have hg := jet_correct (coeffs (deletions k t) 0 [1]) x
  simp only [coeffs_correct,horner,Int.cast_one,map_one,mul_zero,add_zero] at hf hg
  obtain ⟨f₀,f₁,f₂⟩ := hf
  obtain ⟨g₀,g₁,g₂⟩ := hg
  simp [weightedLagValue,lag,fixed,derivative_mul,f₀,f₁,f₂,g₀,g₁,g₂]

def firstFour : List ℕ := [1,2,3,4]
def lastFour : List ℕ := [28,29,30,31]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
/-- Failure at four deletions, immediately after the proven weighted cases
of one, two, and three deletions. -/
theorem four_deletions_obstruction :
    ¬(fixed 31 firstFour + C (1400 : ℝ) * fixed 31 lastFour).Splits (RingHom.id ℝ) := by
  have h : weightedLagValue 31 firstFour lastFour 1400 (-33) < 0 := by decide +kernel
  have h' : (weightedLagValue 31 firstFour lastFour 1400 (-33) : ℝ) < 0 := by exact_mod_cast h
  rw [weightedLagValue_correct] at h'
  norm_num at h'
  exact fun hs => (not_lt_of_ge (lag_nonneg hs (-33))) h'

#print axioms four_deletions_obstruction
def firstTwentyFive := List.range' 1 25
def lastTwentyFive := List.range' 4 25

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
/-- Failure when exactly three barred letters are retained. -/
theorem three_retained_obstruction :
    ¬(fixed 28 firstTwentyFive + C (270 : ℝ) * fixed 28 lastTwentyFive).Splits
      (RingHom.id ℝ) := by
  have h : weightedLagValue 28 firstTwentyFive lastTwentyFive 270 (-22/3) < 0 := by decide +kernel
  have h' : (weightedLagValue 28 firstTwentyFive lastTwentyFive 270 (-22/3) : ℝ) < 0 :=
    by exact_mod_cast h
  rw [weightedLagValue_correct] at h'
  norm_num at h'
  exact fun hs => (not_lt_of_ge (lag_nonneg hs _)) h'

#print axioms three_retained_obstruction
end JacobiStirlingWeighted


