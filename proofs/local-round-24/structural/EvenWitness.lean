import CutMasks

namespace EvenTree

private theorem cases32 (i : Nat) (hi : i < 32) (l : List Nat)
    (hl : l ∈ (partitions 31 (32-(i+1)) (i+1)).map ((i+1) :: ·)) :
    ∃ mask, shape mask = l := by
  have h : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 ∨ i = 8 ∨ i = 9 ∨ i = 10 ∨ i = 11 ∨ i = 12 ∨ i = 13 ∨ i = 14 ∨ i = 15 ∨ i = 16 ∨ i = 17 ∨ i = 18 ∨ i = 19 ∨ i = 20 ∨ i = 21 ∨ i = 22 ∨ i = 23 ∨ i = 24 ∨ i = 25 ∨ i = 26 ∨ i = 27 ∨ i = 28 ∨ i = 29 ∨ i = 30 ∨ i = 31 := by omega
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact validate_sound masks1 _ checked1 l hl
  · exact validate_sound masks2 _ checked2 l hl
  · exact validate_sound masks3 _ checked3 l hl
  · exact validate_sound masks4 _ checked4 l hl
  · exact validate_sound masks5 _ checked5 l hl
  · exact validate_sound masks6 _ checked6 l hl
  · exact validate_sound masks7 _ checked7 l hl
  · exact validate_sound masks8 _ checked8 l hl
  · exact validate_sound masks9 _ checked9 l hl
  · exact validate_sound masks10 _ checked10 l hl
  · exact validate_sound masks11 _ checked11 l hl
  · exact validate_sound masks12 _ checked12 l hl
  · exact validate_sound masks13 _ checked13 l hl
  · exact validate_sound masks14 _ checked14 l hl
  · exact validate_sound masks15 _ checked15 l hl
  · exact validate_sound masks16 _ checked16 l hl
  · exact validate_sound masks17 _ checked17 l hl
  · exact validate_sound masks18 _ checked18 l hl
  · exact validate_sound masks19 _ checked19 l hl
  · exact validate_sound masks20 _ checked20 l hl
  · exact validate_sound masks21 _ checked21 l hl
  · exact validate_sound masks22 _ checked22 l hl
  · exact validate_sound masks23 _ checked23 l hl
  · exact validate_sound masks24 _ checked24 l hl
  · exact validate_sound masks25 _ checked25 l hl
  · exact validate_sound masks26 _ checked26 l hl
  · exact validate_sound masks27 _ checked27 l hl
  · exact validate_sound masks28 _ checked28 l hl
  · exact validate_sound masks29 _ checked29 l hl
  · exact validate_sound masks30 _ checked30 l hl
  · exact validate_sound masks31 _ checked31 l hl
  · exact validate_sound masks32 _ checked32 l hl

/-- Every decreasing list of positive integers summing to 32 occurs as the
component sizes of an explicit edge cut of the indicated tree. -/
theorem every_partition (l : List Nat) (hs : l.sum = 32)
    (hp : ∀ x ∈ l, 0 < x) (hd : l.Pairwise (· ≥ ·)) : ∃ mask, shape mask = l := by
  have upper : ∀ ys : List Nat, ∀ x ∈ ys, x ≤ ys.sum := by
    intro ys
    induction ys with
    | nil => simp
    | cons y ys ih =>
      intro x hx
      rcases List.mem_cons.mp hx with rfl | ht
      · simp
      · have h := ih x ht
        simp only [List.sum_cons]; omega
  have fuel := length_le_sum l hp
  rw [hs] at fuel
  have all := complete l 32 32 fuel hp (fun x hx => hs ▸ upper l x hx) hd
  rw [hs] at all
  change l ∈ (List.range 32).flatMap (fun i => (partitions 31 (32-(i+1)) (i+1)).map ((i+1) :: ·)) at all
  obtain ⟨i, hi, h⟩ := List.mem_flatMap.mp all
  exact cases32 i (List.mem_range.mp hi) l h

#print axioms every_partition
end EvenTree
