import Counting
import Mathlib.Analysis.Convex.Hull
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-! Integer decomposition in the rank-two independence polytope with
three parallel classes. Every lattice point in the constraint model
is a sum of t genuine independent-set incidence vectors. -/
namespace FerroniCertificate.Counting

open Finset

theorem mass_add {n : ℕ} (x y : Block n) : mass (x+y) = mass x + mass y := by
  simp [mass,Finset.sum_add_distrib]

private theorem one_atom {n : ℕ} (x : Block n) (h : 0 < mass x) :
    ∃ u v : Block n, u+v=x ∧ mass u=1 := by
  have hex : ∃ i, 0 < x i := by
    by_contra! z
    have hz : x = 0 := funext (fun i => Nat.eq_zero_of_le_zero (z i))
    simp [hz,mass] at h
  obtain ⟨i,hi⟩ := hex
  let u : Block n := fun j => if j=i then 1 else 0
  let v : Block n := fun j => x j - u j
  refine ⟨u,v,?_,?_⟩
  · funext j
    by_cases hj : j=i
    · subst j; change u i + (x i - u i) = x i
      simp [u]; omega
    · simp [u,v,hj]
  · simp [mass,u]

private theorem atom_of_mass {n : ℕ} (x : Block n) (r : ℕ)
    (hr : r ≤ 1) (hx : r ≤ mass x) :
    ∃ u v : Block n, u+v=x ∧ mass u=r := by
  by_cases h : r=0
  · refine ⟨0,x,by simp,by simp [h,mass]⟩
  · have h' : r=1 := by omega
    subst r
    exact one_atom x hx

private def Admissible (t i j k a b c : ℕ) : Prop :=
  a ≤ 1 ∧ b ≤ 1 ∧ c ≤ 1 ∧ a ≤ i ∧ b ≤ j ∧ c ≤ k ∧ a+b+c ≤ 2 ∧
  i-a ≤ t ∧ j-b ≤ t ∧ k-c ≤ t ∧ (i-a)+(j-b)+(k-c) ≤ 2*t

private theorem choose_two {t i j k : ℕ}
    (hi : i ≤ t+1) (hj : j ≤ t+1) (hk : k ≤ t+1) (h : i+j+k ≤ 2*(t+1)) :
    ∃ a b c, Admissible t i j k a b c := by
  by_cases h₁ : k ≤ i ∧ k ≤ j
  · refine ⟨min i 1,min j 1,0,?_⟩
    unfold Admissible; omega
  by_cases h₂ : j ≤ i ∧ j ≤ k
  · refine ⟨min i 1,0,min k 1,?_⟩
    unfold Admissible; omega
  · refine ⟨0,min j 1,min k 1,?_⟩
    unfold Admissible; omega

/-- In each row the class total is at most one and the row total is at
most two. Since all coordinates are natural, these are precisely the
incidence vectors of independent subsets in the three-class model. -/
def Independent {a b c : ℕ} (p : Block a × Block b × Block c) : Prop :=
  mass p.1 ≤ 1 ∧ mass p.2.1 ≤ 1 ∧ mass p.2.2 ≤ 1 ∧
    mass p.1 + mass p.2.1 + mass p.2.2 ≤ 2

theorem integer_decomposition {a b c : ℕ} (t : ℕ) (p : Lattice a b c t) :
    ∃ rows : List (Block a × Block b × Block c),
      rows.length = t ∧ (∀ r ∈ rows, Independent r) ∧ rows.sum = p.val := by
  induction t with
  | zero =>
    obtain ⟨⟨x,y,z⟩,hx,hy,hz,_⟩ := p
    have allzero {d : ℕ} {v : Block d} (hv : mass v ≤ 0) : v=0 := by
      funext i
      have h := Finset.single_le_sum (f := v) (fun k _ => Nat.zero_le (v k)) (mem_univ i)
      change v i ≤ mass v at h
      exact Nat.eq_zero_of_le_zero (h.trans hv)
    refine ⟨[],rfl,by simp,?_⟩
    change (0 : Block a × Block b × Block c) = (x,y,z)
    exact Prod.ext (allzero (v := x) hx).symm (Prod.ext (allzero (v := y) hy).symm (allzero (v := z) hz).symm)
  | succ t ih =>
    obtain ⟨⟨x,y,z⟩,hx,hy,hz,H⟩ := p
    obtain ⟨i,j,k,hi,hj,hk,ix,jy,kz,rowBound,rx,ry,rz,rTotal⟩ := choose_two hx hy hz H
    obtain ⟨xi,xr,xsum,xmass⟩ := atom_of_mass x i hi ix
    obtain ⟨yj,yr,ysum,ymass⟩ := atom_of_mass y j hj jy
    obtain ⟨zk,zr,zsum,zmass⟩ := atom_of_mass z k hk kz
    have ax := congrArg mass xsum
    have ay := congrArg mass ysum
    have az := congrArg mass zsum
    rw [mass_add,xmass] at ax; rw [mass_add,ymass] at ay; rw [mass_add,zmass] at az
    have hxr : mass x - i = mass xr := by omega
    have hyr : mass y - j = mass yr := by omega
    have hzr : mass z - k = mass zr := by omega
    rw [hxr] at rx; rw [hyr] at ry; rw [hzr] at rz; rw [hxr,hyr,hzr] at rTotal
    obtain ⟨rows,hlen,valid,hsum⟩ := ih ⟨(xr,yr,zr),rx,ry,rz,rTotal⟩
    refine ⟨(xi,yj,zk)::rows,by simp [hlen],?_,?_⟩
    · intro r hr
      rcases List.mem_cons.mp hr with hr|hr
      · subst r; simpa [Independent,xmass,ymass,zmass] using And.intro hi ⟨hj,hk,rowBound⟩
      · exact valid r hr
    · rw [List.sum_cons,hsum]
      exact Prod.ext xsum (Prod.ext ysum zsum)

#print axioms integer_decomposition

abbrev RBlock (n : ℕ) := Fin n → ℝ
abbrev RPoint (a b c : ℕ) := RBlock a × RBlock b × RBlock c

def embed {a b c : ℕ} (p : Block a × Block b × Block c) : RPoint a b c :=
  (fun i => (p.1 i : ℝ), fun i => (p.2.1 i : ℝ), fun i => (p.2.2 i : ℝ))

def vertices (a b c : ℕ) : Set (RPoint a b c) := embed '' {p | Independent p}

def independenceHull (a b c : ℕ) : Set (RPoint a b c) := convexHull ℝ (vertices a b c)

private theorem embed_add {a b c : ℕ} (p q : Block a × Block b × Block c) :
    embed (p+q) = embed p + embed q := by
  ext i <;> simp [embed]

private theorem rows_in_hull {a b c : ℕ} (rows : List (Block a × Block b × Block c))
    (hr : ∀ r ∈ rows, Independent r) :
    ∃ y ∈ independenceHull a b c, (rows.length : ℝ) • y = embed rows.sum := by
  induction rows with
  | nil =>
    refine ⟨embed (0 : Block a × Block b × Block c),
      subset_convexHull ℝ _ ⟨0,by simp [Independent,mass],rfl⟩,?_⟩
    ext i <;> simp [embed]
  | cons r rows ih =>
    have hr' := hr r (by simp)
    obtain ⟨y,hy,he⟩ := ih (fun q hq => hr q (List.mem_cons_of_mem _ hq))
    let n : ℝ := rows.length
    have hn : 0 ≤ n := by dsimp [n]; positivity
    have hp : n+1 ≠ 0 := by linarith
    have hweights : 1/(n+1) + n/(n+1) = 1 := by field_simp; ring
    have ha : (n+1)*(1/(n+1)) = 1 := by field_simp
    have hb : (n+1)*(n/(n+1)) = n := by field_simp
    have hv : embed r ∈ independenceHull a b c := subset_convexHull ℝ _ ⟨r,hr',rfl⟩
    refine ⟨_,(convex_convexHull ℝ _ hv hy (by positivity : 0 ≤ 1/(n+1))
      (by positivity : 0 ≤ n/(n+1)) hweights),?_⟩
    rw [List.length_cons,Nat.cast_add_one,List.sum_cons,embed_add]
    change (n+1) • ((1/(n+1)) • embed r + (n/(n+1)) • y) = _
    rw [smul_add,smul_smul,smul_smul,ha,hb,one_smul]
    exact congrArg (embed r + ·) he

noncomputable def rMass {n : ℕ} (x : RBlock n) : ℝ := ∑ i, x i

private theorem rMass_combo {n : ℕ} (u v : ℝ) (x y : RBlock n) :
    rMass (u • x + v • y) = u*rMass x + v*rMass y := by
  simp [rMass, Finset.mul_sum, Finset.sum_add_distrib]

private theorem rMass_embed {n : ℕ} (x : Block n) :
    rMass (fun i => (x i : ℝ)) = (mass x : ℝ) := by simp [mass,rMass]

private def upper {a b c : ℕ} (p : RPoint a b c) : Prop :=
  rMass p.1 ≤ 1 ∧ rMass p.2.1 ≤ 1 ∧ rMass p.2.2 ≤ 1 ∧
    rMass p.1 + rMass p.2.1 + rMass p.2.2 ≤ 2

private theorem upper_hull {a b c : ℕ} {p : RPoint a b c}
    (hp : p ∈ independenceHull a b c) : upper p := by
  apply convexHull_min (t := {q : RPoint a b c | upper q}) _ _ hp
  · rintro _ ⟨q,h,rfl⟩
    change Independent q at h
    change upper (embed q)
    simp only [upper,embed,rMass_embed]
    unfold Independent at h
    exact_mod_cast h
  · intro x hx y hy u v hu hv huv
    obtain ⟨x₁,x₂,x₃,xTotal⟩ := hx
    obtain ⟨y₁,y₂,y₃,yTotal⟩ := hy
    change upper (u • x + v • y)
    simp only [upper, Prod.fst_add,Prod.snd_add,Prod.smul_fst,Prod.smul_snd,rMass_combo]
    exact ⟨by nlinarith [mul_nonneg hu (sub_nonneg.mpr x₁),mul_nonneg hv (sub_nonneg.mpr y₁)],
      by nlinarith [mul_nonneg hu (sub_nonneg.mpr x₂),mul_nonneg hv (sub_nonneg.mpr y₂)],
      by nlinarith [mul_nonneg hu (sub_nonneg.mpr x₃),mul_nonneg hv (sub_nonneg.mpr y₃)],
      by nlinarith [mul_nonneg hu (sub_nonneg.mpr xTotal),mul_nonneg hv (sub_nonneg.mpr yTotal)]⟩

private theorem rMass_smul {n : ℕ} (k : ℝ) (v : RBlock n) :
    rMass (k • v) = k * rMass v := by simp [rMass,Finset.mul_sum]

/-- For every integer dilation, the class and total inequalities pick
out exactly the nonnegative lattice points in the real independence hull. -/
theorem lattice_iff_in_dilated_hull {a b c t : ℕ} (p : Block a × Block b × Block c) :
    (mass p.1 ≤ t ∧ mass p.2.1 ≤ t ∧ mass p.2.2 ≤ t ∧
      mass p.1 + mass p.2.1 + mass p.2.2 ≤ 2*t) ↔
    ∃ y ∈ independenceHull a b c, (t : ℝ) • y = embed p := by
  constructor
  · intro h
    obtain ⟨rows,hlen,hr,hsum⟩ := integer_decomposition t ⟨p,h⟩
    simpa [hlen,hsum] using rows_in_hull rows hr
  · rintro ⟨y,hy,he⟩
    obtain ⟨h₁,h₂,h₃,hTotal⟩ := upper_hull hy
    have ht : (0:ℝ) ≤ t := by positivity
    have x := congrArg (fun q : RPoint a b c => rMass q.1) he
    have z := congrArg (fun q : RPoint a b c => rMass q.2.1) he
    have w := congrArg (fun q : RPoint a b c => rMass q.2.2) he
    simp only [Prod.smul_fst,Prod.smul_snd,rMass_smul,embed,rMass_embed] at x z w
    exact_mod_cast (show (mass p.1 : ℝ) ≤ t ∧ (mass p.2.1 : ℝ) ≤ t ∧ (mass p.2.2 : ℝ) ≤ t ∧
        (mass p.1 : ℝ) + mass p.2.1 + mass p.2.2 ≤ 2*(t:ℝ) from
      ⟨by nlinarith [mul_nonneg ht (sub_nonneg.mpr h₁)],
      by nlinarith [mul_nonneg ht (sub_nonneg.mpr h₂)],
      by nlinarith [mul_nonneg ht (sub_nonneg.mpr h₃)],
      by nlinarith [mul_nonneg ht (sub_nonneg.mpr hTotal)]⟩)

#print axioms lattice_iff_in_dilated_hull

theorem hull_nonnegative {a b c : ℕ} {p : RPoint a b c} (hp : p ∈ independenceHull a b c) :
    0 ≤ p := by
  apply convexHull_min (t := Set.Ici 0) ?_ ?_ hp
  · rintro _ ⟨q,_,rfl⟩
    exact ⟨fun i => Nat.cast_nonneg _,fun i => Nat.cast_nonneg _,fun i => Nat.cast_nonneg _⟩
  · intro x hx y hy u v hu hv _
    obtain ⟨x₁,x₂,x₃⟩ := hx
    obtain ⟨y₁,y₂,y₃⟩ := hy
    exact ⟨fun i => add_nonneg (mul_nonneg hu (x₁ i)) (mul_nonneg hv (y₁ i)),
      fun i => add_nonneg (mul_nonneg hu (x₂ i)) (mul_nonneg hv (y₂ i)),
      fun i => add_nonneg (mul_nonneg hu (x₃ i)) (mul_nonneg hv (y₃ i))⟩

abbrev ZPoint (a b c : ℕ) := (Fin a → ℤ) × (Fin b → ℤ) × (Fin c → ℤ)

def zEmbed {a b c : ℕ} (q : ZPoint a b c) : RPoint a b c :=
  (fun i => (q.1 i : ℝ), fun i => (q.2.1 i : ℝ), fun i => (q.2.2 i : ℝ))

/-- All ambient integral points of the dilated real independence polytope. -/
abbrev HullLattice (a b c t : ℕ) := {q : ZPoint a b c //
  ∃ y ∈ independenceHull a b c, (t : ℝ) • y = zEmbed q}

def toInteger {a b c : ℕ} (q : Block a × Block b × Block c) : ZPoint a b c :=
  (fun i => (q.1 i : ℤ), fun i => (q.2.1 i : ℤ), fun i => (q.2.2 i : ℤ))

def toNatural {a b c : ℕ} (q : ZPoint a b c) : Block a × Block b × Block c :=
  (fun i => (q.1 i).toNat, fun i => (q.2.1 i).toNat, fun i => (q.2.2 i).toNat)

private theorem toInteger_toNatural {a b c t : ℕ} (p : HullLattice a b c t) :
    toInteger (toNatural p.val) = p.val := by
  obtain ⟨q,y,hy,he⟩ := p
  have h : 0 ≤ zEmbed q := he ▸ smul_nonneg (Nat.cast_nonneg t) (hull_nonnegative hy)
  obtain ⟨h₁,h₂,h₃⟩ := h
  change ∀ i, (0:ℝ) ≤ (q.1 i : ℝ) at h₁
  change ∀ i, (0:ℝ) ≤ (q.2.1 i : ℝ) at h₂
  change ∀ i, (0:ℝ) ≤ (q.2.2 i : ℝ) at h₃
  apply Prod.ext
  · funext i
    exact Int.toNat_of_nonneg (by exact_mod_cast (h₁ i : 0 ≤ (q.1 i : ℝ)))
  · apply Prod.ext
    · funext i
      exact Int.toNat_of_nonneg (by exact_mod_cast (h₂ i : 0 ≤ (q.2.1 i : ℝ)))
    · funext i
      exact Int.toNat_of_nonneg (by exact_mod_cast (h₃ i : 0 ≤ (q.2.2 i : ℝ)))

private theorem zEmbed_toInteger {a b c : ℕ} (p : Block a × Block b × Block c) :
    zEmbed (toInteger p) = embed p := by ext i <;> simp [zEmbed,toInteger,embed]

def latticeEquivHullLattice (a b c t : ℕ) : Lattice a b c t ≃ HullLattice a b c t where
  toFun p := ⟨toInteger p.val, by
    rw [zEmbed_toInteger]
    exact (lattice_iff_in_dilated_hull p.val).mp p.prop⟩
  invFun q := ⟨toNatural q.val, by
    apply (lattice_iff_in_dilated_hull _).mpr
    rw [← zEmbed_toInteger,toInteger_toNatural q]
    exact q.prop⟩
  left_inv p := by apply Subtype.ext; ext i <;> simp [toNatural,toInteger]
  right_inv q := by apply Subtype.ext; exact toInteger_toNatural q

theorem hullLattice_card (a b c t : ℕ) :
    Nat.card (HullLattice a b c t) = Nat.card (Lattice a b c t) :=
  Nat.card_congr (latticeEquivHullLattice a b c t).symm

#print axioms hullLattice_card
end FerroniCertificate.Counting
