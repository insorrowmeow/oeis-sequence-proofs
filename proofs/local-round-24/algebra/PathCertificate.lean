import Mathlib.Data.Int.Basic

/-! Direct path-cut decomposition of the two-hub tree with arms
(25,2,1) and (37,1,1). The pair stores the constant and linear terms in
t for the specialization e_13=1, e_b=t. -/
namespace PathCertificate

abbrev Jet := ℤ × ℤ

def add (a b : Jet) : Jet := (a.1+b.1,a.2+b.2)
def mul (a b : Jet) : Jet := (a.1*b.1, a.1*b.2+a.2*b.1)

/-- Signed power sum of a single kept component, by logarithmic differentiation. -/
def block (b n : ℕ) : Jet :=
  (if n > 0 ∧ n % 13 = 0 then 13 * (-1 : ℤ)^(n/13-1) else 0,
   if b ≤ n ∧ (n-b) % 13 = 0 then (n : ℤ)*(-1 : ℤ)^((n-b)/13) else 0)

/-- Specialization of X(P_n) from Stanley's generating function. -/
def path (b n : ℕ) : Jet :=
  (if n = 0 then 1 else if n % 13 = 0 then 13 * (12 : ℤ)^(n/13-1) else 0,
   if b ≤ n ∧ (n-b)%13=0 then
     let j := (n-b)/13
     (b : ℤ)*(j+1)*(12 : ℤ)^j + ((b : ℤ)-13)*j*(12 : ℤ)^(j-1)
   else 0)

/-- Orders ≤ limit with potentially nonzero path or block value. In the
small range b can itself be divisible by 13; avoid counting such orders twice. -/
def supported (b limit : ℕ) : List ℕ :=
  (List.range (limit+1)).filter fun i =>
    i%13 == 0 || (decide (b≤i) && (i-b)%13 == 0)

def sum (xs : List ℕ) (f : ℕ → Jet) : Jet :=
  xs.foldl (fun s i => add s (f i)) (0,0)

/-- The state of two marked hubs after the outer path tails have detached.
Either no connector edge is cut, or its first and last cut enclose a path
of order m (m=0 means exactly one cut). -/
def trunk (b L u v : ℕ) : Jet :=
  add (block b (u+v+L-1)) <| sum (supported b (L-1)) fun m =>
    mul (path b m) <| sum ((supported b (u+L-1-m)).filter (fun h => decide (u≤h))) fun h =>
      mul (block b h) (block b (v+(u+L-1-m-h)))

/-- Only the two long outer arms admit a detached tail with positive
size: an unattached path of order one or two evaluates identically to zero. -/
def evaluate (L : ℕ) : Jet :=
  let b := L+16
  sum (supported b 25) fun x =>
    sum (supported b 37) fun y =>
      mul (mul (path b x) (path b y)) (trunk b L (29-x) (40-y))

set_option maxRecDepth 10000
set_option maxHeartbeats 10000000

theorem small_distances : ((List.range 37).all fun j => decide ((evaluate (j+1)).2 < 0)) = true := by
  decide

theorem original_distance : (evaluate 73).2 = -670464 := by decide

#print axioms small_distances
#print axioms original_distance

end PathCertificate
