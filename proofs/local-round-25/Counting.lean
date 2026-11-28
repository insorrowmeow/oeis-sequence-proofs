import Mathlib.Data.Finsupp.Multiset
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Sym.Card
import Mathlib.SetTheory.Cardinal.Finite

/-! Integer points of the three-parallel-class independence polytope.
A point consists of three vectors of nonnegative integer coordinates.
We partition these points by the three class sums, obtaining a positive
binomial convolution without subtraction or cancellation. -/
namespace FerroniCertificate.Counting

abbrev Block (n : ℕ) := Fin n → ℕ
def mass {n : ℕ} (v : Block n) := ∑ i, v i
abbrev Fiber (n j : ℕ) := {v : Block n // mass v = j}

instance fiberFinite (n j : ℕ) : Finite (Fiber n j) :=
  Finite.of_equiv (Sym (Fin n) j) (Sym.equivNatSumOfFintype (Fin n) j)

theorem card_fiber (n j : ℕ) : Nat.card (Fiber n j) = Nat.choose (n+j-1) j := by
  have h := Nat.card_congr (Sym.equivNatSumOfFintype (Fin n) j)
  change Nat.card (Sym (Fin n) j) = Nat.card (Fiber n j) at h
  rw [← h,Nat.card_eq_fintype_card,Sym.card_sym_eq_choose,Fintype.card_fin]

abbrev Lattice (a b c t : ℕ) :=
  {p : Block a × Block b × Block c //
    mass p.1 ≤ t ∧ mass p.2.1 ≤ t ∧ mass p.2.2 ≤ t ∧
    mass p.1 + mass p.2.1 + mass p.2.2 ≤ 2*t}

abbrev Indices (t : ℕ) :=
  {s : Fin (t+1) × Fin (t+1) × Fin (t+1) //
    (s.1 : ℕ) + s.2.1 + s.2.2 ≤ 2*t}

abbrev BlocksAt (a b c : ℕ) {t : ℕ} (s : Indices t) :=
  Fiber a s.val.1 × Fiber b s.val.2.1 × Fiber c s.val.2.2

def byMass (a b c t : ℕ) : Lattice a b c t ≃ Σ s : Indices t, BlocksAt a b c s where
  toFun p :=
    ⟨⟨(⟨mass p.1.1, Nat.lt_succ_of_le p.2.1⟩,
       ⟨mass p.1.2.1, Nat.lt_succ_of_le p.2.2.1⟩,
       ⟨mass p.1.2.2, Nat.lt_succ_of_le p.2.2.2.1⟩), p.2.2.2.2⟩,
      ⟨p.1.1,rfl⟩, ⟨p.1.2.1,rfl⟩, ⟨p.1.2.2,rfl⟩⟩
  invFun p :=
    ⟨(p.2.1.val,p.2.2.1.val,p.2.2.2.val),by
      obtain ⟨⟨⟨i,j,k⟩,h⟩,⟨x,hx⟩,⟨y,hy⟩,⟨z,hz⟩⟩ := p
      change mass x ≤ t ∧ mass y ≤ t ∧ mass z ≤ t ∧ mass x + mass y + mass z ≤ 2*t
      exact ⟨hx.trans_le (Nat.le_of_lt_succ i.isLt),
        hy.trans_le (Nat.le_of_lt_succ j.isLt), hz.trans_le (Nat.le_of_lt_succ k.isLt),
        (congrArg₂ (·+·) (congrArg₂ (·+·) hx hy) hz).trans_le h⟩⟩
  left_inv := by intro p; rfl
  right_inv := by
    rintro ⟨⟨⟨⟨i,hi⟩,⟨j,hj⟩,⟨k,hk⟩⟩,h⟩,⟨x,hx⟩,⟨y,hy⟩,⟨z,hz⟩⟩
    change mass x = i at hx
    change mass y = j at hy
    change mass z = k at hz
    subst i; subst j; subst k; rfl

theorem card_lattice (a b c t : ℕ) :
    Nat.card (Lattice a b c t) = ∑ s : Indices t,
      Nat.choose (a+s.val.1-1) s.val.1 *
      (Nat.choose (b+s.val.2.1-1) s.val.2.1 * Nat.choose (c+s.val.2.2-1) s.val.2.2) := by
  rw [Nat.card_congr (byMass a b c t),Nat.card_sigma]
  simp only [BlocksAt,Nat.card_prod,card_fiber]

#print axioms card_lattice

abbrev Simplex (α : Type) [Fintype α] (t : ℕ) := {x : α → ℕ // ∑ i, x i ≤ t}

def insertSlack (α : Type) [Fintype α] (t : ℕ) :
    Simplex α t ≃ {z : Option α → ℕ // ∑ i, z i = t} where
  toFun x := ⟨fun i => i.elim (t - ∑ j, x.val j) x.val, by
    rw [Fintype.sum_option]
    exact Nat.sub_add_cancel x.property⟩
  invFun z := ⟨fun i => z.val (some i),by
    have h := z.property
    rw [Fintype.sum_option] at h
    change (∑ j, z.val (some j)) ≤ t
    omega⟩
  left_inv := by intro x; rfl
  right_inv z := by
    apply Subtype.ext
    funext i
    cases i with
    | some i => rfl
    | none =>
      show t-(∑ j, z.val (some j)) = z.val none
      have h := z.property
      rw [Fintype.sum_option] at h
      omega

noncomputable def simplexSym (α : Type) [Fintype α] [DecidableEq α] (t : ℕ) :
    Simplex α t ≃ Sym (Option α) t :=
  (insertSlack α t).trans (Sym.equivNatSumOfFintype (Option α) t).symm

instance simplexFinite (α : Type) [Fintype α] [DecidableEq α] (t : ℕ) : Finite (Simplex α t) :=
  Finite.of_equiv _ (simplexSym α t).symm

theorem card_simplex (α : Type) [Fintype α] [DecidableEq α] (t : ℕ) :
    Nat.card (Simplex α t) = Nat.choose (Fintype.card α+t) t := by
  rw [Nat.card_congr (simplexSym α t),Nat.card_eq_fintype_card,Sym.card_sym_eq_choose,
    Fintype.card_option,show Fintype.card α+1+t-1 = Fintype.card α+t by omega]

abbrev All (a b c t : ℕ) := {p : Block a × Block b × Block c //
  mass p.1 + mass p.2.1 + mass p.2.2 ≤ 2*t}

abbrev Bad (a b c t : ℕ) := {p : Block a × Block b × Block c //
  mass p.1 + mass p.2.1 + mass p.2.2 ≤ 2*t ∧ t < mass p.1}

def flatten (a b c t : ℕ) : All a b c t ≃ Simplex (Fin a ⊕ Fin b ⊕ Fin c) (2*t) where
  toFun x := ⟨Sum.elim x.val.1 (Sum.elim x.val.2.1 x.val.2.2),by
    simpa [Fintype.sum_sum_type,mass,Nat.add_assoc] using x.property⟩
  invFun x := ⟨(fun i => x.val (.inl i), fun j => x.val (.inr (.inl j)),
      fun k => x.val (.inr (.inr k))),by
    simpa [Fintype.sum_sum_type,mass,Nat.add_assoc] using x.property⟩
  left_inv := by intro x; rfl
  right_inv x := by apply Subtype.ext; funext i; rcases i with i|(j|k) <;> rfl

theorem card_all (a b c t : ℕ) :
    Nat.card (All a b c t) = Nat.choose (a+b+c+2*t) (2*t) := by
  rw [Nat.card_congr (flatten a b c t),card_simplex]
  simp [Nat.add_assoc]

def splitBad (a b c t : ℕ) :
    Bad a b c t ≃ Σ i : Fin t, Fiber a (2*t-i) × Simplex (Fin b ⊕ Fin c) i where
  toFun x := by
    let A := mass x.val.1
    have ha : A ≤ 2*t := by
      have := x.property.1
      dsimp [A]; omega
    have hb : t < A := x.property.2
    refine ⟨⟨2*t-A,by omega⟩,⟨x.val.1,show A = 2*t-(2*t-A) by omega⟩,
      ⟨Sum.elim x.val.2.1 x.val.2.2,?_⟩⟩
    have h := x.property.1
    simp only [Fintype.sum_sum_type,Sum.elim_inl,Sum.elim_inr]
    change mass x.val.2.1 + mass x.val.2.2 ≤ 2*t-A
    dsimp [A]; omega
  invFun x := by
    rcases x with ⟨i,⟨u,hu⟩,⟨v,hv⟩⟩
    refine ⟨(u,fun j => v (.inl j),fun j => v (.inr j)),?_⟩
    rw [Fintype.sum_sum_type] at hv
    change mass u + mass (fun j => v (.inl j)) + mass (fun j => v (.inr j)) ≤ 2*t ∧ t < mass u
    change mass (fun j => v (.inl j)) + mass (fun j => v (.inr j)) ≤ i.val at hv
    have := i.isLt
    omega
  left_inv := by intro x; rfl
  right_inv := by
    rintro ⟨⟨i,hi⟩,⟨u,hu⟩,⟨v,hv⟩⟩
    have he : 2*t-mass u = i := by
      change mass u = 2*t-i at hu
      omega
    subst i
    dsimp only
    apply Sigma.ext
    · rfl
    apply heq_of_eq
    apply Prod.ext
    · rfl
    apply Subtype.ext
    funext j
    cases j <;> rfl

def exclCore (r s t : ℕ) := ∑ i : Fin t,
  Nat.choose (r+(2*t-i)-1) (2*t-i) * Nat.choose (s+i) i

theorem card_bad (a b c t : ℕ) : Nat.card (Bad a b c t) = exclCore a (b+c) t := by
  rw [Nat.card_congr (splitBad a b c t),Nat.card_sigma]
  simp only [Nat.card_prod,card_fiber,card_simplex,Fintype.card_sum,Fintype.card_fin,exclCore]

instance badFinite (a b c t : ℕ) : Finite (Bad a b c t) :=
  Finite.of_equiv _ (splitBad a b c t).symm

instance latticeFinite (a b c t : ℕ) : Finite (Lattice a b c t) :=
  Finite.of_equiv _ (byMass a b c t).symm

abbrev FourParts (a b c t : ℕ) :=
  Lattice a b c t ⊕ Bad a b c t ⊕ Bad b c a t ⊕ Bad c a b t

def classify {a b c t : ℕ} (p : All a b c t) : FourParts a b c t :=
  if h₁ : t < mass p.val.1 then .inr (.inl ⟨p.val,p.property,h₁⟩)
  else if h₂ : t < mass p.val.2.1 then
    .inr (.inr (.inl ⟨(p.val.2.1,p.val.2.2,p.val.1),by
      exact ⟨by simpa only [Nat.add_assoc,Nat.add_left_comm,Nat.add_comm] using p.property,h₂⟩⟩))
  else if h₃ : t < mass p.val.2.2 then
    .inr (.inr (.inr ⟨(p.val.2.2,p.val.1,p.val.2.1),by
      exact ⟨by simpa only [Nat.add_assoc,Nat.add_left_comm,Nat.add_comm] using p.property,h₃⟩⟩))
  else .inl ⟨p.val, Nat.le_of_not_lt h₁,Nat.le_of_not_lt h₂,Nat.le_of_not_lt h₃,p.property⟩

def forget {a b c t : ℕ} : FourParts a b c t → All a b c t
  | .inl p => ⟨p.val,p.property.2.2.2⟩
  | .inr (.inl p) => ⟨p.val,p.property.1⟩
  | .inr (.inr (.inl p)) => ⟨(p.val.2.2,p.val.1,p.val.2.1),by
      simpa only [Nat.add_assoc,Nat.add_left_comm,Nat.add_comm] using p.property.1⟩
  | .inr (.inr (.inr p)) => ⟨(p.val.2.1,p.val.2.2,p.val.1),by
      simpa only [Nat.add_assoc,Nat.add_left_comm,Nat.add_comm] using p.property.1⟩

def splitAll (a b c t : ℕ) : All a b c t ≃ FourParts a b c t where
  toFun := classify
  invFun := forget
  left_inv p := by
    unfold classify; split_ifs <;> rfl
  right_inv p := by
    rcases p with p|(p|(p|p))
    · simp [forget,classify,not_lt_of_ge p.property.1,not_lt_of_ge p.property.2.1,
        not_lt_of_ge p.property.2.2.1]
    · simp [forget,classify,p.property.2]
    · have g := p.property.1
      have h := p.property.2
      have hn : ¬ t < mass p.val.2.2 := by omega
      simp [forget,classify,hn,h]
    · have g := p.property.1
      have h := p.property.2
      have hn : ¬ t < mass p.val.2.1 := by omega
      have hn' : ¬ t < mass p.val.2.2 := by omega
      simp [forget,classify,hn,hn',h]

theorem signed_lattice_count (a b c t : ℕ) :
    Nat.card (Lattice a b c t) = Nat.choose (a+b+c+2*t) (2*t) -
      (exclCore a (b+c) t + exclCore b (c+a) t + exclCore c (a+b) t) := by
  have h := Nat.card_congr (splitAll a b c t)
  simp only [FourParts,Nat.card_sum,card_all,card_bad] at h
  omega

#print axioms signed_lattice_count

end FerroniCertificate.Counting
