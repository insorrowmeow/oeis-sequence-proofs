"""Produce Lean edge-cut certificates for the 32-vertex non-spider."""
from pathlib import Path
from cut_partitions import cut_table, replay, nonspider_parents


def desc(total, maximum):
    if total == 0:
        yield ()
    for first in range(1, min(total, maximum)+1):
        for tail in desc(total-first, first):
            yield (first,) + tail


def make(directory):
    parents = nonspider_parents()
    table = cut_table(parents)
    sets = {}
    for l in desc(32, 32):
        k = table[tuple(reversed(l))]
        assert replay(parents,k) == tuple(reversed(l))
        sets.setdefault(l[0], []).append(k)
    assert len(table) == sum(map(len, sets.values())) == 8349
    decls = ["import EvenTree", "namespace EvenTree",
             "set_option maxRecDepth 1000000", "set_option maxHeartbeats 0", ""]
    for x, ks in sets.items():
        decls.append(f"def masks{x} : List Nat := [")
        decls.append(",\n".join("  "+", ".join(map(str,ks[i:i+12])) for i in range(0,len(ks),12))+"]")
        decls.append(f"theorem checked{x} : validate masks{x} ((partitions 31 {32-x} {x}).map ({x} :: ·)) = true := by decide")
    decls.append("end EvenTree")
    (directory/"CutMasks.lean").write_text("\n".join(decls)+"\n",encoding="utf-8",newline="\n")
    cases = " ∨ ".join(f"i = {k}" for k in range(32))
    branches = "\n".join(f"  · exact validate_sound masks{k} _ checked{k} l hl" for k in range(1,33))
    final = f"""import CutMasks

namespace EvenTree

private theorem cases32 (i : Nat) (hi : i < 32) (l : List Nat)
    (hl : l ∈ (partitions 31 (32-(i+1)) (i+1)).map ((i+1) :: ·)) :
    ∃ mask, shape mask = l := by
  have h : {cases} := by omega
  rcases h with {' | '.join(['rfl']*32)}
{branches}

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
"""
    (directory/"EvenWitness.lean").write_text(final,encoding="utf-8",newline="\n")


if __name__ == "__main__":
    make(Path(__file__).resolve().parent)
