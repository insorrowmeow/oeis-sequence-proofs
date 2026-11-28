import EvenWitness

namespace EvenTree

/-- The parent of each nonzero vertex in the explicit labelled tree. -/
def parent (j : Nat) : Nat :=
  if j ∈ [1, 2, 4, 16] then 0 else if j = 15 then 8 else j - 1

def edge (a b : Nat) : Bool := decide (0 < b ∧ b < 32 ∧ parent b = a)

def neighbors (i : Nat) : List Nat :=
  (List.range 32).filter (fun j => edge i j || edge j i)

def degree (i : Nat) := (neighbors i).length

/-- These lists also exhibit the degree-four centre, the additional branching
vertex, and the unique leaf adjacent to the centre. -/
theorem degrees : (List.range 32).filter (fun i => 4 ≤ degree i) = [0] ∧
    neighbors 0 = [1, 2, 4, 16] ∧ (neighbors 0).filter (fun i => degree i = 1) = [1] ∧
    neighbors 8 = [7, 9, 15] := by decide

/-- A connected block has a spanning-tree construction: start at singleton
vertices, then join two constructed blocks by an edge with endpoints in them. -/
inductive Connected : List Nat → Prop
  | single (x) : Connected [x]
  | bridge {a b : List Nat} {u v : Nat} : Connected a → Connected b →
      u ∈ a → v ∈ b → edge u v = true → Connected (a ++ b)

/-- Ordinary undirected reachability using only vertices in `block`. -/
inductive Walk (block : List Nat) : Nat → Nat → Prop
  | stay {u} : u ∈ block → Walk block u u
  | step {u v} : u ∈ block → v ∈ block → edge u v = true → Walk block u v
  | reverse {u v} : Walk block u v → Walk block v u
  | join {u v w} : Walk block u v → Walk block v w → Walk block u w

theorem Walk.enlarge {a b : List Nat} (h : ∀ z ∈ a, z ∈ b) {u v} (w : Walk a u v) : Walk b u v := by
  induction w with
  | stay hu => exact .stay (h _ hu)
  | step hu hv e => exact .step (h _ hu) (h _ hv) e
  | reverse _ ih => exact .reverse ih
  | join _ _ ih₁ ih₂ => exact .join ih₁ ih₂

theorem Connected.walk {b : List Nat} (h : Connected b) :
    ∀ u ∈ b, ∀ v ∈ b, Walk b u v := by
  induction h with
  | single z =>
    intro u hu v hv
    simp only [List.mem_singleton] at hu hv
    subst u; subst v
    exact .stay (by simp)
  | @bridge a b x y _ _ hx hy e ia ib =>
    have wa {u v : Nat} (hu : u ∈ a) (hv : v ∈ a) : Walk (a ++ b) u v :=
      (ia u hu v hv).enlarge (fun _ h => List.mem_append_left b h)
    have wb {u v : Nat} (hu : u ∈ b) (hv : v ∈ b) : Walk (a ++ b) u v :=
      (ib u hu v hv).enlarge (fun _ h => List.mem_append_right a h)
    have wxy : Walk (a ++ b) x y := .step (List.mem_append_left b hx) (List.mem_append_right a hy) e
    intro u hu v hv
    rcases List.mem_append.mp hu with hu | hu <;> rcases List.mem_append.mp hv with hv | hv
    · exact wa hu hv
    · exact .join (wa hu hx) (.join wxy (wb hy hv))
    · exact .join (wb hu hy) (.join (.reverse wxy) (wa hx hv))
    · exact wb hu hv

inductive Build
  | one (v : Nat)
  | attach (left right : Build)

def Build.root : Build → Nat
  | .one v => v
  | .attach l _ => l.root

def Build.verts : Build → List Nat
  | .one v => [v]
  | .attach l r => l.verts ++ r.verts

def Build.valid : Build → Bool
  | .one _ => true
  | .attach l r => l.valid && r.valid && edge l.root r.root

abbrev Blocks := List Nat × List (List Nat)

def mergeBlocks (mask child : Nat) (a b : Blocks) : Blocks :=
  if mask.testBit (child-1) then (a.1, b.1 :: b.2 ++ a.2)
  else (a.1 ++ b.1, b.2 ++ a.2)

def Build.blocks (mask : Nat) : Build → Blocks
  | .one v => ([v], [])
  | .attach l r => mergeBlocks mask r.root (l.blocks mask) (r.blocks mask)

def sizes (b : Blocks) : State := (b.1.length, b.2.map List.length)

def Build.raw (mask : Nat) : Build → State
  | .one _ => singleton
  | .attach l r => join mask r.root (l.raw mask) (r.raw mask)

theorem sizes_raw (mask : Nat) (t : Build) : sizes (t.blocks mask) = t.raw mask := by
  induction t with
  | one => rfl
  | attach l r il ir =>
    simp only [Build.raw, Build.blocks, ← il, ← ir, sizes, mergeBlocks, join]
    split <;> simp

private theorem reorder (a b c d : List Nat) :
    (a ++ b ++ c ++ d).Perm ((a ++ d) ++ (b ++ c)) := by
  simpa only [List.append_assoc] using
    (List.perm_append_comm (l₁ := b ++ c) (l₂ := d)).append_left a

theorem blocks_cover (t : Build) (mask : Nat) :
    ((t.blocks mask).1 ++ (t.blocks mask).2.flatten).Perm t.verts := by
  induction t with
  | one => simp [Build.blocks, Build.verts]
  | attach l r il ir =>
    have h := (reorder (l.blocks mask).1 (r.blocks mask).1
      (r.blocks mask).2.flatten (l.blocks mask).2.flatten).trans (il.append ir)
    simp only [Build.blocks, Build.verts, mergeBlocks]
    split <;> simpa only [List.flatten_cons, List.flatten_append, List.append_assoc] using h

theorem blocks_connected (t : Build) (mask : Nat) (hv : t.valid = true) :
    t.root ∈ (t.blocks mask).1 ∧ Connected (t.blocks mask).1 ∧
    ∀ b ∈ (t.blocks mask).2, Connected b := by
  induction t with
  | one v => exact ⟨by simp [Build.root, Build.blocks], .single v, by simp [Build.blocks]⟩
  | attach l r il ir =>
    simp only [Build.valid, Bool.and_eq_true] at hv
    obtain ⟨hL, cL, fL⟩ := il hv.1.1
    obtain ⟨hR, cR, fR⟩ := ir hv.1.2
    have others : ∀ b ∈ (r.blocks mask).2 ++ (l.blocks mask).2, Connected b := by
      intro b hb
      rcases List.mem_append.mp hb with h | h
      · exact fR _ h
      · exact fL _ h
    simp only [Build.root, Build.blocks, mergeBlocks]
    split
    · exact ⟨hL, cL, fun b hb => (List.mem_cons.mp hb).elim (fun h => h ▸ cR) (others b)⟩
    · exact ⟨List.mem_append_left _ hL, .bridge cL cR hL hR hv.2, others⟩

/-- `chain i k` starts at i, followed by k consecutive new vertices. -/
def chain (i : Nat) : Nat → Build
  | 0 => .one i
  | k+1 => .attach (.one i) (chain (i+1) k)

def exampleTree : Build :=
  let at8 := Build.attach (chain 8 6) (.one 15)
  let at4 := Build.attach (.one 4) (.attach (.one 5) (.attach (.one 6) (.attach (.one 7) at8)))
  let root := Build.attach (.one 0) (.one 1)
  let root := Build.attach root (chain 2 1)
  let root := Build.attach root at4
  Build.attach root (chain 16 15)

theorem example_valid : exampleTree.valid = true := by decide
theorem example_vertices : exampleTree.verts = List.range 32 := by decide

theorem sizes_shape (mask : Nat) :
    descending ((exampleTree.blocks mask).1.length :: (exampleTree.blocks mask).2.map List.length) =
    shape mask := by
  have h := sizes_raw mask exampleTree
  change descending ((sizes (exampleTree.blocks mask)).1 :: (sizes (exampleTree.blocks mask)).2) = _
  rw [h]
  rfl

private theorem ins_perm (x : Nat) (xs : List Nat) : (ins x xs).Perm (x :: xs) := by
  induction xs with
  | nil => exact .refl _
  | cons y ys ih =>
    simp only [ins]
    split
    · exact .refl _
    · exact (ih.cons y).trans (.swap x y ys)

theorem descending_perm (xs : List Nat) : xs.Perm (descending xs) := by
  induction xs with
  | nil => exact .refl _
  | cons x xs ih => exact (ih.cons x).trans (ins_perm x (descending xs)).symm

/-- The blocks exhaust each vertex exactly once, each comes with a spanning
tree made of actual edges, and their sizes coincide up to permutation with
the requested list. -/
theorem connected_partition (l : List Nat) (hs : l.sum = 32)
    (hp : ∀ x ∈ l, 0 < x) (hd : l.Pairwise (· ≥ ·)) :
    ∃ blocks : List (List Nat), blocks.flatten.Perm (List.range 32) ∧
      (∀ b ∈ blocks, ∀ u ∈ b, ∀ v ∈ b, Walk b u v) ∧ (blocks.map List.length).Perm l := by
  obtain ⟨k, hk⟩ := every_partition l hs hp hd
  obtain ⟨_, hc, hf⟩ := blocks_connected exampleTree k example_valid
  refine ⟨(exampleTree.blocks k).1 :: (exampleTree.blocks k).2, ?_, ?_, ?_⟩
  · rw [← example_vertices]
    exact blocks_cover exampleTree k
  · intro b hb
    exact ((List.mem_cons.mp hb).elim (fun h => h ▸ hc) (hf b)).walk
  · have heq := (sizes_shape k).trans hk
    rw [← heq]
    exact descending_perm _

#print axioms connected_partition
end EvenTree
