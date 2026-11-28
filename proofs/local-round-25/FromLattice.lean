import LatticeIdentity
import Numerator
import Counting

/-! Connect the finite arithmetic certificate with the cardinalities of
literal integer-coordinate vectors in the dilations. -/
namespace FerroniCertificate.FromLattice
open FerroniCertificate FerroniCertificate.Counting
open FerroniCertificate.Numerator FerroniCertificate.Example1164 FerroniCertificate.Lattice

def table (d : ℕ) : Array ℕ := (diag d 2329).toArray
def entry (a : Array ℕ) (i : ℕ) := a[i]?.getD 0
theorem entry_table (d i : ℕ) (h : i < 2329) :
    entry (table d) i = (d+i).choose i := by
  simp [entry, table, diag_eq, List.getElem?_range' h]

def exc (t : ℕ) (a b : Array ℕ) :=
  ∑ i : Fin t, entry a (2*t-i) * entry b i

theorem exc_table (d e t : ℕ) (ht : t ≤ 1164) :
    exc t (table d) (table e) = exclCore (d+1) e t := by
  unfold exc exclCore
  apply Finset.sum_congr rfl
  intro i _
  have := i.isLt
  rw [entry_table _ _ (by omega), entry_table _ _ (by omega)]
  congr 2
  omega

structure Tables where
  whole : Array ℕ
  a : Array ℕ
  ac : Array ℕ
  b : Array ℕ
  bc : Array ℕ
  c : Array ℕ
  cc : Array ℕ
  h : Array ℤ

def data : Tables :=
  ⟨table 1164, table 2, table 1161, table 560, table 603, table 599,
   table 564, coeffs.toArray⟩

def countWith (v : Tables) (t : ℕ) :=
  entry v.whole (2*t) - (exc t v.a v.ac + exc t v.b v.bc + exc t v.c v.cc)

def predictWith (v : Tables) (t : ℕ) : ℤ :=
  ∑ i : Fin (t+1), (v.h[i.val]?.getD 0) * (entry v.whole (t-i) : ℤ)

theorem countWith_eq (t : ℕ) (ht : t ≤ 1164) :
    countWith data t = Nat.card (Counting.Lattice 3 561 600 t) := by
  rw [signed_lattice_count]
  unfold countWith data
  simp only [entry_table _ _ (show 2*t < 2329 by omega), exc_table _ _ _ ht]

theorem predictWith_eq (t : ℕ) (ht : t ≤ 1164) :
    predictWith data t =
      transform (fun k => (Nat.choose (1164+k) k : ℤ)) (term coeffs) t := by
  unfold predictWith transform data term
  apply Finset.sum_congr rfl
  intro i _
  simp only [List.getElem?_toArray, entry_table _ _ (show t-i.val < 2329 by omega)]

def agreement (v : Tables) : Bool := (List.range 1165).all fun t =>
    (countWith v t : ℤ) == predictWith v t

theorem verified_table : agreement data = true := by native_decide

theorem count_transform (t : ℕ) (ht : t ≤ 1164) :
    (Nat.card (Counting.Lattice 3 561 600 t) : ℤ) =
    transform (fun k => (Nat.choose (1164+k) k : ℤ)) (term coeffs) t := by
  rw [← countWith_eq _ ht, ← predictWith_eq _ ht]
  exact eq_of_beq (List.all_eq_true.mp verified_table t (List.mem_range.mpr (by omega)))

set_option maxRecDepth 10000 in
theorem length_certificate : coeffs.length ≤ 1164+1 := by decide

theorem independence_numerator_not_realRooted (cs : List ℤ) (hc : cs.length ≤ 1164+1)
    (h : ∀ t ≤ 1164, transform (fun k => (Nat.choose (1164+k) k : ℤ)) (term cs) t =
      (Nat.card (Counting.Lattice 3 561 600 t) : ℤ)) :
    ¬RealRooted (ofCoeffs cs) := by
  have e := ehrhart_numerator_unique 1164 hc length_certificate
    (fun t ht => (h t ht).trans (count_transform t ht))
  rw [e, coeffs_eq]
  exact explicit_polynomial_not_realRooted

#print axioms independence_numerator_not_realRooted
end FerroniCertificate.FromLattice
