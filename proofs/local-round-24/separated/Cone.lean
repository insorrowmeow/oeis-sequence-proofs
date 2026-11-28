import Mathlib.LinearAlgebra.BilinearMap
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.NormNum

/-! Boundary messages for proper colourings at 2, -1+6i and -1-6i.
The entries encode one real value and a pair of complex conjugates. -/
namespace Separated

abbrev V := ℤ × ℤ × ℤ
def unit : V := (1, 1, 0)

def step : V →ₗ[ℤ] V where
  toFun v := (-2*v.2.1-12*v.2.2, 2*v.1-v.2.1-6*v.2.2, v.2.2-6*v.2.1)
  map_add' := by rintro ⟨x,y,z⟩ ⟨a,b,c⟩; ext <;> simp <;> ring
  map_smul' := by rintro n ⟨a,b,c⟩; ext <;> simp <;> ring

def finish : V →ₗ[ℤ] ℤ where
  toFun v := 2*v.1-2*v.2.1-12*v.2.2
  map_add' := by rintro ⟨x,y,z⟩ ⟨a,b,c⟩; simp; ring
  map_smul' := by rintro n ⟨a,b,c⟩; simp; ring

def times : V →ₗ[ℤ] V →ₗ[ℤ] V :=
  LinearMap.mk₂ ℤ (fun v w : V => (v.1*w.1, v.2.1*w.2.1-v.2.2*w.2.2, v.2.2*w.2.1+v.2.1*w.2.2))
    (by rintro ⟨x,y,z⟩ ⟨a,b,c⟩ ⟨p,q,r⟩; ext <;> simp <;> ring)
    (by rintro n ⟨a,b,c⟩ ⟨p,q,r⟩; ext <;> simp <;> ring)
    (by rintro ⟨x,y,z⟩ ⟨a,b,c⟩ ⟨p,q,r⟩; ext <;> simp <;> ring)
    (by rintro n ⟨a,b,c⟩ ⟨p,q,r⟩; ext <;> simp <;> ring)

def path : ℕ → V →ₗ[ℤ] V
  | 0 => LinearMap.id
  | n+1 => step.comp (path n)

def g : Fin 3 → V
  | 0 => (82,181,-198)
  | 1 => (2014,1171,-1284)
  | 2 => (13066,10561,-8310)

inductive Positive : V → Prop
  | gen (i : Fin 3) : Positive (g i)
  | add {u v} : Positive u → Positive v → Positive (u+v)
  | smul (n : ℤ) (hn : 0 < n) {u} : Positive u → Positive (n • u)

theorem map_cone (f : V →ₗ[ℤ] V) (base : ∀ i, Positive (f (g i))) {u} (hu : Positive u) :
    Positive (f u) := by
  induction hu with
  | gen i => exact base i
  | add _ _ a b => rw [map_add]; exact .add a b
  | smul n hn _ a => rw [map_smul]; exact .smul n hn a

theorem positive_eval (f : V →ₗ[ℤ] ℤ) (base : ∀ i, 0 < f (g i)) {u} (hu : Positive u) :
    0 < f u := by
  induction hu with
  | gen i => exact base i
  | add _ _ a b => rw [map_add]; exact add_pos a b
  | smul n hn _ a => rw [map_smul]; exact mul_pos hn a

theorem step_cone {v} (h : Positive v) : Positive (step v) := by
  apply map_cone _ _ h
  intro i
  fin_cases i
  · exact (show step (g 0) = g 1 by decide) ▸ Positive.gen 1
  · exact (show step (g 1) = g 2 by decide) ▸ Positive.gen 2
  · change Positive (step (g 2))
    rw [show step (g 2) = (148:ℤ) • g 0 + (33:ℤ) • g 1 by decide]
    exact .add (.smul _ (by decide) (.gen 0)) (.smul _ (by decide) (.gen 1))

theorem path_cone (n) {v} (h : Positive v) : Positive (path n v) := by
  induction n with
  | zero => exact h
  | succ n ih => exact step_cone ih

theorem path_add (m n) (v : V) : path (m+n) v = path n (path m v) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg step ih

def attach (marked : Bool) : V →ₗ[ℤ] V := if marked then times (step unit) else LinearMap.id
def polarity (marked : Bool) : ℤ := if marked then -1 else 1
def forkMap (marked : Bool) : V →ₗ[ℤ] V →ₗ[ℤ] V :=
  times.compr₂ ((polarity marked) • ((path 8).comp (attach marked)))

/-! The six distinct entries of each symmetric table are coordinates of the
signed eight-edge extension in the three rays. -/
def entries (m : Bool) (i j : Fin 3) : V :=
  let p := min i j
  let q := max i j
  match m,p,q with
  | false,0,0 => (145421100,103985343,13879144)
  | false,0,1 => (873367240,691191006,98769033)
  | false,0,2 => (10094363532,5879211655,793996764)
  | false,1,1 => (4026882420,4919909377,858360558)
  | false,1,2 => (54797532504,40957431570,6561723697)
  | false,_,_ => (588860588332,332430168543,49645488816)
  | true,0,0 => (2275288952,361906842,27208665)
  | true,0,1 => (14617816884,2386010849,194737290)
  | true,0,2 => (101060949000,12439496718,744196529)
  | true,1,1 => (91535107488,16382972628,1703498807)
  | true,1,2 => (634392342260,86654814081,7694915382)
  | true,_,_ => (4192232965272,345894059330,17259689337)

def blend (c : V) := c.1 • g 0 + c.2.1 • g 1 + c.2.2 • g 2

set_option maxRecDepth 16000 in
set_option maxHeartbeats 2000000 in
theorem fork_certificate : ∀ m i j, forkMap m (g i) (g j) = blend (entries m i j) ∧
    0 < (entries m i j).1 ∧ 0 < (entries m i j).2.1 ∧ 0 < (entries m i j).2.2 := by decide

theorem fork_cone (m) {v w} (hv : Positive v) (hw : Positive w) :
    Positive (forkMap m v w) := by
  apply map_cone ((forkMap m).flip w) _ hv
  intro i
  apply map_cone (forkMap m (g i)) _ hw
  intro j
  obtain ⟨h, h0, h1, h2⟩ := fork_certificate m i j
  rw [h]
  exact .add (.add (.smul _ h0 (.gen 0)) (.smul _ h1 (.gen 1))) (.smul _ h2 (.gen 2))

end Separated
