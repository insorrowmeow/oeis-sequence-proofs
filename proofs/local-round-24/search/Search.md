# A census of degree-four trees through 38 vertices

**Computational result.** Every tree of maximum degree exactly four on at most 38 vertices has a chromatic symmetric function with a negative elementary coefficient. Together with Foster Tom's theorem for maximum degree at least five, this verifies the Dahlberg–She–van Willigenburg conjecture through order 38. Li reported a verification for all trees through order 21 in §4 of his paper. This census makes no claim about the conjecture at unrestricted order or about priority for the computational bound. [Original conjecture](https://doi.org/10.37236/8930) · [Tom](https://doi.org/10.1016/j.aam.2026.103044) · [Li, §4](https://arxiv.org/html/2503.09484v2#S4)

| Consecutive filters on orders 3–38 | Types |
| --- | ---: |
| Unlabeled trees of maximum degree exactly four | 14,220,927,890,907 |
| All two-part connected partition types exist | 3,620,455,922 |
| All partitions into equal parts with at most one smaller part exist as well | 1,243 |
| All connected partition types exist (CPET) | 289 |
| CPET with a negative coefficient of one triple and all remaining pairs | 196 |
| Other CPET with a negative exact specialization | 93 |

The total counts include classes eliminated by counting entire groups of rooted trees. The computation evaluates individual trees only after the indicated reductions. [Counts by order](counts.txt) · [All 1,243 survivors and their exact certificates](certificates.jsonl)

Two fixed integer substitutions suffice for all 289 trees with every connected partition type in this range. Use $(e_1,e_2,e_3,e_4)=(0,2,1,2)$ and $(0,0,2,1)$, setting every higher $e_j$ to zero. Exactly 179 trees give a negative value only under the first substitution, 71 under both, and 39 only under the second. Reproduce these counts with `python verify_survivors.py certificates.jsonl --replay --fixed-pair`.

## The split-size tests

We use Wolfgang's necessary condition for elementary positivity. For every integer partition of the order of the tree, deleting edges must give connected components of precisely the specified sizes. [Li, Theorem 1.2](https://arxiv.org/html/2503.09484v2#S1)

A rooted branch is an unordered list of at most three smaller rooted branches. Listing multisets by total size produces exactly one of each rooted isomorphism type. The branch acquires a parent edge when attached. A vertex with three children inside a branch then has degree four.

Every tree has a centroid. At a centroid each incident branch has size at most $h=\lfloor n/2\rfloor$. Two centroids occur only at the ends of an edge with sides of equal size. Counting multisets of at most four branches of total size $n-1$ counts a tree twice precisely when two distinct halves of order $h$ are joined. If there are $r$ possible rooted halves, subtract $\binom r2$ in even order. Apply this count once at degree bound four and once at bound three, taking their difference. The two overall degree-bound counts can also be compared with [A000602](https://oeis.org/A000602) and [A000672](https://oeis.org/A000672).

Passing every two-block test requires an edge with sides of orders $h$ and $n-h$. Join rooted trees of these two sizes across their roots. Root at the root of the larger side when the sizes differ. Every proper descendant subtree in both halves has size at most $h$. Its size is the smaller side of its incident cut, and the bridge itself contributes $h$. The union of these sets must be $\{1,\ldots,h\}$. We group candidates by their size masks to skip all incompatible pairs. For even $n$ sort the two halves. For odd $n$, two bridge choices occur only when the centroid has two branches of order $h$ and no other branch. In this case sort those two branches. A second implementation enumerated centroid multisets directly up to order 30. The two implementations agreed on every row and on all 209 surviving trees through order 30. [Generator](CentroidSearch.cs)

For the next test fix $q\ge2$ and a possible root $v$. Cut precisely the edges whose side away from $v$ is divisible by $q$. Every component away from the root has positive size divisible by $q$. The root component has positive size congruent to $n$ modulo $q$. Thus the number of cuts is at most $\lfloor(n-1)/q\rfloor$. Equality gives a partition into blocks of size $q$ and one block of size $1+((n-1)\bmod q)$. Conversely, given such a partition take $v$ in the exceptional block, or in any block when all are equal. All boundaries are divisible-side cuts, so the maximum is attained. Moving the root across an edge changes the cut count by the divisibility indicator of the new away side minus the old indicator. A maximum path sum computes the best root in linear time for each modulus. The implementation tabulates these sums per rooted isomorphism type before joining the halves.

## Exactly testing the survivors

At a rooted subtree record the size of the unfinished root component and the multiset of sizes of completed components. Joining a child allows exactly two decisions. Keeping the edge merges its two root components. Deleting the edge finalizes the child's root component. Induction over the children yields every attainable connected partition. For speed, the main verifier closes only blocks of size at least two. To recover any requested singleton blocks, merge them temporarily with a larger requested block and delete leaves one by one inside that connected block. The all-singleton partition always exists.

For an odd-order tree, write $n=2m+1$ and let its bipartition have classes $A,B$ of sizes $a,b$. Let $U$ consist of the vertices whose deletion leaves only even-order components. The first chromatic witness used by the verifier is

$$
[e_3 e_2^{m-1}]X_T=(-1)^{m+b}\left(b-a+\sum_{v\in U\cap A}2^{\deg v}-\sum_{v\in U\cap B}2^{\deg v}\right).
$$

To see this, specialize $e_2=1,e_3=s$ and the remaining elementary functions to zero. Homogeneity makes the desired coefficient the first derivative at zero. The roots of $z^3+z-s$ at zero are $i,-i,0$ and their derivatives are $-1/2,-1/2,1$. The two proper colorings using only the first two colors contribute $(-1)^{m+b}(b-a)$. Exactly one vertex $v$ may use the third color for a further first-order contribution. Each component left after deletion can exchange its two colors. The contributions cancel on odd-order components. Otherwise their total is $(-1)^{m+b-\mathbf1_{v\in B}}2^{\deg v}$. This parity and deletion method also appears in the [prior work on Li's sign question](https://itsdavis.com/solved-conjectures/results/li-coefficient-sign/).

For other chromatic witnesses, fix nonnegative integers $e_1,\ldots,e_d$ and put all higher elementary functions equal to zero. Work with a formal color $z$ satisfying its monic degree-$d$ characteristic polynomial. If $f_j(z)$ is a child's color polynomial and $s_j$ its sum over colors, the root's color polynomial is $z\prod_j(s_j-f_j(z))$. Reduce modulo the characteristic polynomial at every multiplication. Newton's identities evaluate the final sum over the $d$ colors exactly, including multiplicities. A negative value certifies a negative elementary coefficient. The verifier uses integer arithmetic throughout. [Verification code](verify_survivors.py)

## Smallest even order and smallest odd-order sign exception

The first even-order CPET tree of maximum degree four occurs at order 32, where exactly four isomorphism types qualify. Start with a degree-four vertex and arms of lengths 1, 2, 12 and 16. Independently on each long arm one may shorten its end by one vertex and attach a leaf at distance five from the center. The four choices give the four types. Their values at $e_2=e_3=1$ and all other $e_j=0$ are $-65548$ (no forks), $-30821$ (short arm fork), $-23729$ (long arm fork), and $-17899$ (both forks). Two further modular survivors have a fork at distance seven on the shorter arm. Each misses exactly the type $(5,13,14)$.

The unforked spider already follows from the 2010 characterization by Juszczyk and Zioło, Theorem 2.1, at $(b,c)=(13,17)$ in their arm-order convention. The exhaustive range here determines the minimum even order and all the trees attaining it. [Juszczyk and Zioło](https://yadda.icm.edu.pl/baztech/element/bwmeta1.element.baztech-article-AGHT-0002-0020/c/Juszczyk.pdf)

An independent script constructs all six graphs directly from these descriptions. It counts their $2^{31}$ edge subsets grouped by component sizes and constructs a physical cut mask for every attainable partition. It tests the mask on the actual edges. In every CPET case it verifies all 8,349 types. It obtains the specializations independently via Stanley's power-sum edge-subset formula. [Independent order-32 check](check_order32.py)

Among odd CPET trees of maximum degree four, the smallest with nonnegative $[e_3 e_2^{(n-3)/2}]X_T$ has 23 vertices and coefficient $+5$. The tree itself is the published example $G_{10}$ of Tang, Wang and Wang. Earlier work already gives counterexamples to Li's sign question. The new computation here determines the minimum order across all such trees. [Tang–Wang–Wang, §6, Figure 6.2](https://arxiv.org/html/2610.39481v1#S6) · [Previously published solution of Li's question](https://itsdavis.com/solved-conjectures/results/li-coefficient-sign/)

## Reproduce

The following commands use a C# compiler and Python 3.10 or newer. On Mono, prefix the executable with `mono`. Run from this directory. The full generator used approximately 2 GiB of resident memory on the test computer.

```text
csc /nologo /optimize+ /out:CentroidSearch.exe CentroidSearch.cs
./CentroidSearch.exe 3 38 candidates.txt rerun-counts.txt --halves
python verify_survivors.py candidates.txt --expect certificates.jsonl
python check_counts.py
python check_order32.py
```

Compare `rerun-counts.txt` with [counts.txt](counts.txt). [Independent counts](check_counts.py) verifies every degree-bound total by the tree dissymmetry formula using generating series for planted trees. To replay the certificate stage and independently check all 1,177 odd-order coefficients, run `python verify_survivors.py certificates.jsonl --replay --independent-signs`. This extracts the linear term of the specialization $(e_2,e_3)=(1,s)$ by rational interpolation at integer values of $s$. Running the generator without `--halves` uses the slower direct centroid method.
