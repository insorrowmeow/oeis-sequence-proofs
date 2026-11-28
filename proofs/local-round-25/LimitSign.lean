import Mathlib.Data.Nat.Factorial.Basic

namespace IndependenceMoments

def Q : Nat := Nat.factorial 41 * Nat.factorial 10

def coeff (j : Nat) : Int :=
  ((List.range (min j 2 + 1)).foldl (fun acc i =>
    acc + (Nat.factorial 29 * (500*Q)^j) /
    (Nat.factorial (j-i) * Nat.factorial (29+j+i))) 0 : Nat)

def foldSum (n : Nat) (f : Nat → Int) : Int :=
  (List.range n).foldl (fun acc i => acc + f i) 0

def powers : Nat → List Int
  | 0 => [0]
  | j+1 =>
    let prev := powers j
    let next := -((j+1 : Nat) : Int) * coeff (j+1) -
      foldSum j (fun i => coeff (i+1) * prev.getD (j-i) 0)
    prev ++ [next]

def f : List Int := [0,12,134,386,393,128]

def scaledLimit : Int :=
  let p := powers 10
  foldSum 6 (fun i => foldSum 6 (fun j =>
    f.getD i 0 * f.getD j 0 * p.getD (i+j) 0 * (Q : Int)^(10-(i+j))))

set_option maxRecDepth 32000 in
set_option maxHeartbeats 6000000 in
theorem negative : scaledLimit * 296042917536185121833740747374020184 =
    -(1054407978478990104362886153411475625 : Int) * (Q : Int)^10 ∧
    scaledLimit < -3*(Q : Int)^10 := by decide

#print axioms negative
end IndependenceMoments
