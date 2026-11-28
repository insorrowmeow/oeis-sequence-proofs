import Std

namespace EvenTree

/-- Generate positive partitions in decreasing order, with a length and part bound. -/
def partitions : Nat → Nat → Nat → List (List Nat)
  | 0, n, _ => if n = 0 then [[]] else []
  | d + 1, n, cap =>
    if n = 0 then [[]] else
    ((List.range (min cap n)).flatMap fun i =>
      (partitions d (n - (i+1)) (i+1)).map ((i+1) :: ·))

theorem complete (l : List Nat) (fuel cap : Nat)
    (hl : l.length ≤ fuel) (pos : ∀ x ∈ l, 0 < x)
    (upper : ∀ x ∈ l, x ≤ cap) (order : l.Pairwise (· ≥ ·)) :
    l ∈ partitions fuel l.sum cap := by
  induction l generalizing fuel cap with
  | nil => cases fuel <;> simp [partitions]
  | cons x xs ih =>
    cases fuel with
    | zero => simp at hl
    | succ d =>
      have hx := pos x (by simp)
      have hcap := upper x (by simp)
      have hle : xs.length ≤ d := by simpa using hl
      have hn : x + xs.sum ≠ 0 := by omega
      simp only [List.sum_cons, partitions, if_neg hn, List.mem_flatMap]
      refine ⟨x-1, ?_, ?_⟩
      · simp only [List.mem_range]
        omega
      · have eq : x-1+1 = x := by omega
        rw [eq]
        have sub : x + xs.sum - x = xs.sum := by omega
        rw [sub]
        exact List.mem_map.mpr ⟨xs, ih d x hle (fun a ha => pos a (by simp [ha]))
          (List.pairwise_cons.mp order).1 (List.pairwise_cons.mp order).2, rfl⟩

theorem length_le_sum (l : List Nat) (h : ∀ x ∈ l, 0 < x) : l.length ≤ l.sum := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    have hx := h x (by simp)
    have hi := ih (fun a ha => h a (by simp [ha]))
    simp only [List.length_cons, List.sum_cons]
    omega

/-- A boundary edge is named by its child minus one; a set bit removes it.
The first entry counts the component containing the current root and the list
stores the sizes of the finished components. -/
abbrev State := Nat × List Nat
def singleton : State := (1, [])
def join (mask child : Nat) (parent below : State) : State :=
  if mask.testBit (child-1) then
    (parent.1, below.1 :: below.2 ++ parent.2)
  else (parent.1+below.1, below.2 ++ parent.2)

/-- Attach the vertices numbered start,...,start+length-1 as a path. -/
def path (mask start : Nat) : Nat → State
  | 0 => singleton
  | n+1 => join mask start singleton (path mask (start+1) n)

def ins (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y::ys => if y ≤ x then x::y::ys else y :: ins x ys

def descending : List Nat → List Nat
  | [] => []
  | x::xs => ins x (descending xs)

/-- Edge list: 0-1, 0-2-3, 0-4-5-6-7-8-9-10-11-12-13-14,
8-15, and 0-16-17-...-31. -/
def shape (mask : Nat) : List Nat :=
  let at8 := join mask 15 (path mask 9 6) singleton
  let at7 := join mask 8 singleton at8
  let at6 := join mask 7 singleton at7
  let at5 := join mask 6 singleton at6
  let at4 := join mask 5 singleton at5
  let center := join mask 1 singleton singleton
  let center := join mask 2 center (path mask 3 1)
  let center := join mask 4 center at4
  let center := join mask 16 center (path mask 17 15)
  descending (center.1 :: center.2)

/-- Check paired lists without any assumption about their generation. -/
def validate : List Nat → List (List Nat) → Bool
  | [], [] => true
  | k::ks, l::ls => decide (shape k = l) && validate ks ls
  | _, _ => false

theorem validate_sound (ks : List Nat) (ls : List (List Nat))
    (h : validate ks ls = true) : ∀ l ∈ ls, ∃ k, shape k = l := by
  induction ks generalizing ls with
  | nil => cases ls <;> simp_all [validate]
  | cons k ks ih =>
    cases ls with
    | nil => simp
    | cons l ls =>
      simp only [validate, Bool.and_eq_true, decide_eq_true_eq] at h
      intro p hp
      rcases List.mem_cons.mp hp with rfl | ht
      · exact ⟨k, h.1⟩
      · exact ih ls h.2 p ht

end EvenTree
