# A 32-vertex tree with a connected partition of every type

Let $T$ have vertices $0,\ldots,31$ and the edges of the following paths, with each consecutive pair joined:

```text
0–1
0–2–3
0–4–5–6–7–8–9–10–11–12–13–14
8–15
0–16–17–18–19–20–21–22–23–24–25–26–27–28–29–30–31
```

**Theorem.** The tree $T$ admits a connected partition of every integer partition type of 32. Its unique vertex of degree four is adjacent to exactly one leaf. It is neither a spider nor a caterpillar.

By inspection vertex 0 has degree four, vertex 8 has degree three and all remaining vertices have degree at most two. Vertex 1 is the only leaf adjacent to vertex 0. A spider has at most one vertex of degree greater than two. Deleting all leaves of $T$ leaves vertex 0 adjacent to 2, 4 and 16, so the resulting tree is not a path, as a caterpillar would require.

**Proof of the partition property.** In a tree a cut gives a connected partition by taking the components of the remaining edges. Conversely, cutting the edges between the blocks of a connected partition recovers it. For each edge from a parent to a child $j$, assign bit $j-1$ of a natural number. A one in that position removes the edge.

For each such cut the computation starts with a root component of size 1. When adjoining a rooted subtree it keeps the list of completed component sizes. A cut edge completes the attached subtree's root component. A retained edge joins the two root components and adds their sizes. This recurrence calculates the component orders by induction on the subtree. Sorting the final root size together with all completed sizes gives the function `shape` in [EvenTree.lean](EvenTree.lean). Its `path` function attaches a successive path by the same rule, and `shape` spells out the five paths displayed above.

The same file proves that every decreasing list of positive integers occurs in its partition generator when given its total sum and adequate length and part bounds. For each generated partition of 32, [CutMasks.lean](CutMasks.lean) supplies an actual edge cut and proves by kernel reduction that the component sizes equal the listed partition. There are 8,349 checks. [EvenWitness.lean](EvenWitness.lean) combines the certificates with generator completeness. Its conclusion is `∃ mask, shape mask = l` for every decreasing positive list `l` of sum 32. The final theorem `connected_partition` in [ConnectedWitness.lean](ConnectedWitness.lean) constructs the actual vertex blocks. It proves they exhaust the vertices 0 through 31 exactly once, every block has a spanning tree assembled from edges of the specified graph, and the multiset of block sizes equals the requested partition. ∎

**Prior work and scope.** This one witness gives negative answers to Li's first question in Problem 4.6 and to Problems 4.7 and 4.8. All three implications concern connected partitions. Verifying connected partitions does not establish $e$-positivity. Historical examples already give negative answers to the three assertions. Horňák and Woźniak's Table 2 contains the tree they denote $S(2,5,31,57)$, of order $1+(2-1)+(5-1)+(31-1)+(57-1)=92$, with a single leaf adjacent to its centre. Juszczyk and Zioło's Theorem 2.1 gives the order-32 *spider* on taking $(b,c)=(13,17)$. Tang, Wang and Wang's Proposition 5.2 and Corollary 5.3 also give a degree-four non-spider of composite order, e.g. $G_{58}$ has $119=7\cdot17$ vertices. The present certificate supplies an even, non-caterpillar witness with independent machine checks. The full degree-four $e$-positivity conjecture remains a separate question. [Li, §4](https://arxiv.org/html/2503.09484v2#S4) · [Horňák and Woźniak, Table 2](https://umv.science.upjs.sk/preprints/dokumenty/A3-2006.pdf#page=17) · [Juszczyk and Zioło, Theorem 2.1](https://opuscula.agh.edu.pl/vol30/2/art/opuscula_math_3010.pdf) · [Tang, Wang and Wang, §5](https://arxiv.org/html/2610.39481v1#S5)

## Why 32 is the smallest even order

Suppose a tree of even order $n$ with a degree-four vertex $v$ admits every connected partition type. By the degree theorem of Barth and Fournier, $v$ has a leaf neighbor. The partition into pairs gives a perfect matching. Exactly one branch of $T-v$ has odd order: it contains the mate of $v$. Since there is a branch of order one, that branch is the odd one. Write the four orders as $(1,2a,2b,2c)$, with $1\le a\le b\le c$. Then $n=2+2(a+b+c)$. In the partition into two equal halves, the half avoiding $v$ is contained in a single branch, forcing $2c\ge n/2$. [Barth and Fournier, *A degree bound on decomposable trees*](https://www.sciencedirect.com/science/article/pii/S0012365X06000215)

These inequalities leave just 44 triples with $n<32$. For each triple, [SmallOrders.lean](SmallOrders.lean) exhibits a partition consisting of $x$ parts of size $p$ and $y$ of size $q$, with at most two distinct sizes. Removing a part of either available size for the block containing $v$, the others cannot be distributed over bins of sizes $1,2a,2b,2c$. Any connected block avoiding $v$ must lie entirely on one branch, so this rules out that type. For example, at $n=12$ the only possible orders are $(1,2,2,6)$ and the type $(4,4,4)$ is impossible. The proof in Lean quantifies over all triples satisfying the bounds and proves nonexistence for all choices of branch allocations by induction and finite certificates. Thus every even-order tree satisfying the conditions has order at least 32, and the tree above attains equality. The structural reduction to four bin capacities is given in this paragraph. The file is standalone and its axiom report for `missing_partition` is `[propext, Quot.sound]`.

## Reproduction

From this directory in PowerShell with Lean 4.19.0 on `PATH`, run the following four modules in order. The finite certificate module consumes most of the checking time. Setting `-j 1` limits simultaneous checks on memory-constrained machines.

```powershell
$env:LEAN_PATH = (Get-Location).Path
lean -s 131072 -o EvenTree.olean EvenTree.lean
lean -s 131072 -j 1 -o CutMasks.olean CutMasks.lean
lean -s 131072 -o EvenWitness.olean EvenWitness.lean
lean -s 131072 ConnectedWitness.lean
lean -s 131072 SmallOrders.lean
```

The verified axiom report is `[propext, Quot.sound]`. The certificate uses `decide` and kernel reduction. One may independently rebuild the witnesses with `python -B make_cert.py` or replay both the non-spider and the corresponding spider with `python -B cut_partitions.py`. The Lean theorem uses the included masks directly and requires only Lean's standard library.
