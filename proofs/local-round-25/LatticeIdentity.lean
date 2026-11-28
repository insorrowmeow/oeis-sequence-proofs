import Counterexample

/-! Tables for the stars-and-bars count in the dilated independence polytope.
The entry at (d,k) is choose (d+k) k. -/
namespace FerroniCertificate.Lattice
open FerroniCertificate.Example1164

def diagFrom (d : ℕ) : ℕ → ℕ → ℕ → List ℕ
  | 0, _, _ => []
  | len+1, k, z => z :: diagFrom d len (k+1) (z*(d+k+1)/(k+1))

def diag (d len : ℕ) : List ℕ := diagFrom d len 0 1

theorem diagFrom_eq (d len k : ℕ) :
    diagFrom d len k ((d+k).choose k) =
    (List.range' k len).map (fun j => (d+j).choose j) := by
  induction len generalizing k with
  | zero => rfl
  | succ len ih =>
    simp only [diagFrom, List.range'_succ, List.map_cons]
    congr 1
    have h : (d+k).choose k * (d+k+1) / (k+1) = (d+k+1).choose (k+1) := by
      rw [Nat.mul_comm, Nat.succ_mul_choose_eq, Nat.mul_div_cancel _ (Nat.succ_pos _)]
    rw [h]
    exact ih (k+1)

theorem diag_eq (d len : ℕ) : diag d len =
    (List.range' 0 len).map (fun j => (d+j).choose j) := by
  simpa [diag] using diagFrom_eq d len 0

end FerroniCertificate.Lattice
