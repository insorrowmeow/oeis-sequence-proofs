import SeparatedTrees
import Mathlib.Data.Complex.Basic

/-! Literal proper three-colour assignments, with arbitrary indeterminates
specialized to three complex weights. A forest is attached to a single
boundary vertex of an optional prescribed colour. -/
namespace Separated
namespace Coloring

inductive C | red | plus | minus deriving DecidableEq
open C
inductive Forest
  | empty
  | vertex (children : Forest)
  | beside (first second : Forest)

def allow (p : Option C) (c : C) (as : List (List C)) : List (List C) :=
  if p = some c then [] else as.map (c :: ·)

def pairs : List (List C) → List (List C) → List (List C)
  | [], _ => []
  | a::as, bs => (bs.map (a ++ ·)) ++ pairs as bs

def assignments : Forest → Option C → List (List C)
  | .empty, _ => [[]]
  | .beside a b, p => pairs (assignments a p) (assignments b p)
  | .vertex a, p => allow p red (assignments a (some red)) ++
      allow p plus (assignments a (some plus)) ++ allow p minus (assignments a (some minus))

noncomputable def wt (x : C → ℂ) (a : List C) := (a.map x).prod
noncomputable def total (x : C → ℂ) (as : List (List C)) := (as.map (wt x)).sum
noncomputable def csf (x : C → ℂ) (t : Forest) (p : Option C) := total x (assignments t p)

theorem total_append (x) (as bs : List (List C)) :
    total x (as ++ bs) = total x as + total x bs := by simp [total]
theorem total_prepend (x) (a) (bs : List (List C)) :
    total x (bs.map (a ++ ·)) = wt x a * total x bs := by
  induction bs with
  | nil => simp [total]
  | cons b bs ih =>
    change wt x (a++b) + total x (bs.map (a ++ ·)) = wt x a * (wt x b + total x bs)
    rw [ih]; simp [wt,mul_add]

theorem total_pairs (x) (as bs : List (List C)) :
    total x (pairs as bs) = total x as * total x bs := by
  induction as with
  | nil => simp [pairs,total]
  | cons a as ih =>
    rw [pairs,total_append,total_prepend,ih]
    change _ = (wt x a + total x as) * total x bs
    ring

theorem total_allow (x) (p) (c) (as : List (List C)) :
    total x (allow p c as) = if p = some c then 0 else x c * total x as := by
  split_ifs with h
  · simp [allow,h,total]
  · simp only [allow,h,if_false]
    exact (total_prepend x [c] as).trans (by simp [wt])

noncomputable def transition (x : C → ℂ) (f : C → ℂ) (p : Option C) : ℂ :=
    (if p = some red then 0 else x red * f red) +
    (if p = some plus then 0 else x plus * f plus) +
    (if p = some minus then 0 else x minus * f minus)

theorem csf_vertex (x a p) : csf x (.vertex a) p =
    transition x (fun c => csf x a (some c)) p := by
  simp only [csf, assignments, total_append, total_allow,transition]
theorem csf_beside (x a b p) : csf x (.beside a b) p = csf x a p * csf x b p :=
  total_pairs _ _ _

def palette : C → ℂ
  | red => ⟨2,0⟩
  | plus => ⟨-1,6⟩
  | minus => ⟨-1,-6⟩

def view (v : V) : C → ℂ
  | red => ⟨v.1,0⟩
  | plus => ⟨v.2.1,v.2.2⟩
  | minus => ⟨v.2.1,-v.2.2⟩

theorem view_step (v : V) (c) :
    transition palette (view v) (some c) = view (step v) c := by
  rcases v with ⟨a,b,d⟩
  cases c <;> apply Complex.ext <;>
    simp [transition,view,palette,step,Complex.add_re,Complex.add_im,Complex.mul_re,Complex.mul_im] <;> ring

theorem view_product (u v : V) (c) :
    view u c * view v c = view (times u v) c := by
  rcases u with ⟨a,b,d⟩; rcases v with ⟨h,j,k⟩
  cases c <;> apply Complex.ext <;>
    simp [view,times,Complex.mul_re,Complex.mul_im]
  all_goals ring

theorem view_finish (v : V) :
    transition palette (view v) none = (finish v : ℂ) := by
  rcases v with ⟨a,b,d⟩; apply Complex.ext <;>
    simp [transition,view,palette,finish,Complex.add_re,Complex.add_im,Complex.mul_re,Complex.mul_im] <;> ring

def models (a : Forest) (v : V) := ∀ c, csf palette a (some c) = view v c
theorem empty_models : models .empty unit := by
  intro c; cases c <;> apply Complex.ext <;> simp [csf,assignments,total,wt,view,unit]
theorem vertex_models {a v} (h : models a v) : models (.vertex a) (step v) := by
  intro c; rw [csf_vertex,funext h,view_step]
theorem beside_models {a b u v} (h : models a u) (j : models b v) :
    models (.beside a b) (times u v) := by
  intro c; rw [csf_beside,h,j,view_product]

def extend : ℕ → Forest → Forest
  | 0, a => a
  | n+1, a => .vertex (extend n a)
theorem extend_models (n) {a v} (h : models a v) : models (extend n a) (path n v) := by
  induction n with
  | zero => exact h
  | succ n ih => exact vertex_models ih

def marked : Bool → Forest → Forest
  | false, a => a
  | true, a => .beside (.vertex .empty) a
theorem marked_models (m) {a v} (h : models a v) : models (marked m a) (attach m v) := by
  cases m
  · exact h
  · exact beside_models (vertex_models empty_models) h

def realize : Branch → Forest
  | .tip k => extend (3+k) .empty
  | .join m k a b => extend (8+k) (marked m (.beside (realize a) (realize b)))
theorem realizes (b : Branch) : models (realize b) b.msg := by
  induction b with
  | tip k => exact extend_models _ empty_models
  | join m k a b h j => exact extend_models _ (marked_models _ (beside_models h j))

def tree (m : Bool) (a b c : Branch) : Forest :=
  .vertex (marked m (.beside (realize a) (.beside (realize b) (realize c))))

theorem proper_coloring_sum (m : Bool) (a b c : Branch) :
    csf palette (tree m a b c) none = (rootValue m a b c : ℂ) := by
  unfold tree; rw [csf_vertex]
  rw [funext (marked_models m (beside_models (realizes a) (beside_models (realizes b) (realizes c)))),
    view_finish]
  rfl

noncomputable def elementary (x : C → ℂ) : ℕ → ℂ
  | 0 => 1
  | 1 => x red + x plus + x minus
  | 2 => x red*x plus + x red*x minus + x plus*x minus
  | 3 => x red*x plus*x minus
  | _+4 => 0
def elementaryNat : ℕ → ℕ
  | 0 => 1 | 1 => 0 | 2 => 33 | 3 => 74 | _+4 => 0
theorem palette_elementary (n) : elementary palette n = (elementaryNat n : ℂ) := by
  rcases n with _|n; · norm_num [elementary, elementaryNat]
  rcases n with _|n; · apply Complex.ext <;> norm_num [elementary,elementaryNat,palette]
  rcases n with _|n; · apply Complex.ext <;> norm_num [elementary,elementaryNat,palette,Complex.mul_re,Complex.mul_im]
  rcases n with _|n; · apply Complex.ext <;> norm_num [elementary,elementaryNat,palette,Complex.mul_re,Complex.mul_im]
  simp [elementary,elementaryNat]

/-! Elementary monomials may repeat, representing arbitrary nonnegative
integer coefficients. Specializing any e-positive symmetric function to
three variables gives such an expansion in this finite degree. -/
def EPositive3 (a : Forest) := ∃ terms : List (List ℕ), ∀ x : C → ℂ,
  csf x a none = (terms.map fun powers => (powers.map (elementary x)).prod).sum

theorem palette_prod (ps : List ℕ) :
    (ps.map (elementary palette)).prod = ((ps.map elementaryNat).prod : ℕ) := by
  induction ps with
  | nil => simp
  | cons k ps ih => simp [palette_elementary, ih]

theorem palette_sum (terms : List (List ℕ)) :
    (terms.map fun ps => (ps.map (elementary palette)).prod).sum =
    ((terms.map fun ps => (ps.map elementaryNat).prod).sum : ℕ) := by
  induction terms with
  | nil => simp
  | cons a as ih =>
    simp only [List.map_cons,List.sum_cons,Nat.cast_add]
    rw [ih,palette_prod]

theorem separated_not_ePositive (m : Bool) (a b c : Branch)
    (odd : Odd (m.toNat+a.marks+b.marks+c.marks)) : ¬ EPositive3 (tree m a b c) := by
  rintro ⟨terms,H⟩
  have eq := H palette
  rw [proper_coloring_sum,palette_sum] at eq
  have neg := odd_marks_negative m a b c odd
  have e : rootValue m a b c = (((terms.map fun ps => (ps.map elementaryNat).prod).sum : ℕ) : ℤ) := by
    exact_mod_cast eq
  omega

#print axioms separated_not_ePositive
end Coloring
end Separated
