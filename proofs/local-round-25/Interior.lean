import Mathlib.Data.Nat.Choose.Basic

/- The arithmetic of a real-root obstruction involving only 19 coefficients
obtained from interior counts by Ehrhart reciprocity. -/
namespace Interior

def binomDiag (d : Nat) : Nat → Nat
  | 0 => 1
  | k+1 => binomDiag d k * (d+k+1)/(k+1)

theorem binomDiag_eq (d k : Nat) : binomDiag d k = (d+k).choose k := by
  induction k with
  | zero => simp [binomDiag]
  | succ k ih =>
    unfold binomDiag
    rw [ih, Nat.mul_comm, Nat.succ_mul_choose_eq, Nat.mul_div_cancel _ (Nat.succ_pos _)]
    rfl

def excluded (c lower total : Nat) : Nat :=
  ((List.range' lower (total+1-lower)).map fun s =>
    binomDiag (c-1) s * binomDiag (1164-c) (total-s)).sum

def interiorCount (j : Nat) : Int :=
  let total := 37+2*j
  (binomDiag 1164 total : Int) - (excluded 600 (j+1) total + excluded 561 (j+40) total : Nat)

def top (counts : List Int) (j : Nat) : Int :=
  ((List.range (j+1)).map fun i =>
    (-1:Int)^i*(binomDiag (1165-i) i : Int)* counts[j-i]!).sum

def moments (cs : List Int) : Nat → List Int
  | 0 => [564]
  | k+1 =>
    let ss := moments cs k
    let z := -((k+1 : Nat) : Int) * cs[k+1]! -
      ((List.range' 1 k).map fun i => cs[i]! * ss[k+1-i]!).sum
    ss ++ [z]

def linear (r : Int) (p : List Int) : List Int :=
  List.zipWith (fun a b => a-r*b) (0::p) (p++[0])

def value : Int :=
  let l := (List.range 19).map interiorCount
  let h := (List.range 19).map (top l)
  let ell := h[0]!
  let cs := (List.range 19).map fun j => (-1:Int)^j*h[j]!*ell^(j-1)
  let ss := moments cs 18
  let square := ([170,300,400,520,661] : List Int).foldl (fun p z =>
    linear (z*ell) (linear (z*ell) p)) [1]
  (List.zipWith (·*·) square (ss.drop 8)).sum

set_option maxHeartbeats 0 in
set_option maxRecDepth 200000 in
theorem negative_square : value < 0 := by decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 200000 in
theorem rational_bounds :
    -842 * 10^39 * (interiorCount 0)^18 < value ∧
    value < -841 * 10^39 * (interiorCount 0)^18 := by decide

#print axioms negative_square
#print axioms rational_bounds
end Interior
