import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-! Integer certificates for the tree in Horňák–Marczyk–Woźniak, Figure 1,
and its connector extensions. The extraction of the CSF coefficient by
Stanley's identity, and the connected-subtree split, are proved in the note.
-/
namespace Marczyk

/-- Let a,b be the integer quotients of the two long arms by q.
The trunk coefficient is taken at k=a+b+1. This is the unshifted
term and the two singly shifted terms of (1+x)/(1-(q-1)x)^2,
after factoring out (q-1)^(k-2). -/
def scaledF (q a b : ℤ) :=
  let r := q-1
  let k := a+b+1
  r^2*(k+1) + r*k - q*((b+1)*r+b + (a+1)*r+a)

/-- The corresponding coefficient at k-1 after dividing by 1+x. -/
def scaledH (q a b : ℤ) :=
  (a+b+1)*(q-1) - q*(a+b)

theorem scaled_extraction (q a b n : ℤ) :
    (n-q*(a+b+1))*scaledF q a b - q*scaledH q a b =
    (1-q*(a+b+1))*n + q^2*((a+b+1)^2-1) := by
  unfold scaledF scaledH
  ring

theorem scaled_negative (q k n : ℤ) (hq : 2 ≤ q) (hk : 1 ≤ k)
    (hn : q*k+1 ≤ n) : (1-q*k)*n + q^2*(k^2-1) < 0 := by
  have hqk : 0 ≤ q*k-1 := by
    nlinarith [mul_nonneg (show 0 ≤ q by omega) (show 0 ≤ k-1 by omega)]
  nlinarith [mul_nonneg hqk (show 0 ≤ n-q*k-1 by omega),
             mul_nonneg (show 0 ≤ q-2 by omega) (show 0 ≤ q+2 by omega)]

/-- Path value at e₁₃ = 1 and eᵢ = 0 for all i ≠ 13, for a path of
13j vertices. Its generating function is (1+z¹³)/(1-12z¹³). -/
def path : ℕ → ℤ
  | 0 => 1
  | j+1 => 13 * 12^j

/-- Sums the contributions at the hub of a spider. Each arm may have
0 up to its quotient by 13 tail blocks removed. The interior retains
at least the central vertex, which the terminal test enforces. -/
def hub (total : ℕ) : List ℕ → ℤ
  | [] => if total = 0 then 0 else 13 * (-1 : ℤ)^(13*total-1)
  | arm :: arms =>
      ((List.range (min total (arm / 13) + 1)).map
        (fun j => path j * hub (total-j) arms)).sum

example : hub 3 [25,2,1,10] = -156 := by decide
example : hub 4 [25,2,1,23] = -1872 := by decide
example : hub 4 [37,1,1,12] = -1872 := by decide

/-- Weight on the side toward the left hub when omitting 13i vertices.
At i=3,4 omitting the hub makes the entire omitted spider one component.
At i=1 the hub stays and a pendant path is omitted. -/
def left : ℕ → ℤ
  | 0 => 1
  | 1 => path 1
  | 3 => hub 3 [25,2,1,10]
  | 4 => hub 4 [25,2,1,23]
  | _ => 0

def right : ℕ → ℤ
  | 0 => 1
  | 1 => path 1
  | 2 => path 2
  | 4 => hub 4 [37,1,1,12]
  | _ => 0

def weights (i : ℕ) : ℤ :=
  ((List.range (i+1)).map (fun j => left j * right (i-j))).sum

theorem five_weights :
    weights 0 = 1 ∧ weights 1 = 26 ∧ weights 2 = 325 ∧
    weights 3 = 1872 ∧ weights 4 = -5772 := by decide

def coeff (n : ℤ) :=
    n * weights 0 - (n-13) * weights 1 + (n-26) * weights 2 -
    (n-39) * weights 3 + (n-52) * weights 4

theorem affine (n : ℤ) : coeff n = 365040 - 7344*n := by
  obtain ⟨h0,h1,h2,h3,h4⟩ := five_weights
  unfold coeff
  rw [h0,h1,h2,h3,h4]
  ring

theorem negative (L : ℕ) (h : 38 ≤ L) : coeff (L+68 : ℤ) < 0 := by
  rw [affine]
  omega

theorem published_example : coeff 141 = -670464 := by decide

#print axioms affine
#print axioms negative
#print axioms published_example
#print axioms scaled_extraction
#print axioms scaled_negative

end Marczyk
