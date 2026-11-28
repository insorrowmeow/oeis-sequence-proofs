# The first failure of arbitrary weights for Jacobi–Stirling descents

Let `A(k,S)` be the polynomial counting Jacobi–Stirling permutations by their number of internal descents, after deleting the barred letters whose indices belong to `S`. Each index from 1 to k contributes two unbarred copies. The ordered alphabet has barred j immediately below unbarred j. The entries strictly between two copies of j must be larger than j.

Gessel, Lin, and Zeng conjectured that the sum over **all** deletion sets of a given size has only real roots. Ma and Wang proved a stronger conclusion for five infinite families: arbitrary nonzero nonnegative weights work when the number of deleted letters is 1, 2, or 3, or when the number retained is 1 or 2. We determine the first order at which the arbitrary-weight property fails outside their families. The full unweighted conjecture remains open in the sources we found. [Original paper, Conjecture 15](https://arxiv.org/abs/1201.0622) · [Ma and Wang, Corollary 2](https://arxiv.org/html/2610.03111v1#S4)

## Computing a fixed-set polynomial

Start with polynomial 1 and word length 0. Inserting a new maximum, either as a singleton or as an identical adjacent pair, applies the operator

$$D_m f=(1+mx)f+x(1-x)f',$$

where m is the length before insertion. Among the m+1 gaps of a word with d descents, the d descent gaps and the final gap preserve the number of descents. Each of the remaining m−d gaps creates one. The same count applies to the empty word. Inserting an equal pair creates no descent within the pair. Thus each monomial of degree d contributes terms of degrees d and d+1 with multipliers d+1 and m−d.

For each j from 1 to k, first insert barred j as a singleton if it is retained, then insert the pair jj. At that stage jj must be adjacent because it is the largest letter. Removing the pair and then the singleton, when present, uniquely inverts the construction. Increment the length by the actual number of inserted letters at each step.

## Order 13

Let S consist of 1 through 7 and T of 7 through 13. Define the degree-18 polynomial

$$H=A(13,S)+149A(13,T).$$

For any real polynomial p write $L(p)=(p')^2-pp''$. The product rule gives $L(fg)=g^2 L(f)+f^2 L(g)$. The expression is 1 for a monic linear factor and 0 for a constant. Thus every polynomial that splits over the reals satisfies $L(p)(u)\geq0$ for every real u, including at multiple roots.

The insertion recurrence gives the following exact values.

| Quantity at −8 | Integer |
|---|---:|
| H | −11631541957228778110686223290 |
| H′ | 31746284320251928405126677930 |
| H″ | −1093293042611514211568346202440 |
| (H′)²−HH″ | −11708857328539864475919113666691197842481363928699433742700 |

Consequently H has a nonreal conjugate pair. Strict negativity also persists if all the omitted deletion sets are given sufficiently small positive weights, by continuity of this expression in the coefficients.

## Minimal order for arbitrary nonnegative weights

The file `mesh.json` gives rational points for every pair (k,i) with 1 ≤ k ≤ 12 and 0 ≤ i ≤ k. For each family the verifier computes all fixed-set polynomials, checks their common degree d = 2k−i−1, and checks positivity of their leading and constant coefficients.

For d ≥ 2 the verifier also checks d−1 strictly increasing negative rational points. At the j-th point, counting from 1, every summand has sign $(-1)^{d-j}$. Hence every nonzero nonnegative combination has the same signs. Its signs at the negative end of the real line and at 0 are $(-1)^d$ and +. By the intermediate value theorem each of the d successive intervals contains a negative root. Degree d forces all of them to be simple. Positivity gives the same conclusion for degree 1, and the positive constant case is immediate.

The integer-only check covers all 8,190 deletion sets in 90 families. Together with H this makes 13 the smallest possible order for a failure with arbitrary nonnegative weights.

## Bounds on each root from two deletion patterns

**Theorem.** Fix k and i. Sort the roots of each fixed-set polynomial increasingly. At every index, the smallest possible root is attained by deleting the **last** i indices, and the largest by deleting the **first** i indices.

**Proof.** Put $u=x/(1-x)$, an increasing change of variables from the negative real axis onto $(-1,0)$. For a polynomial f of degree d with simple negative roots, define $P_m(u)=(1+u)^m f(u/(1+u))$. When $m>d$, the insertion formula and the chain rule give

$$
(1+u)^{m+1}(D_m f)(u/(1+u))=(1+u)\frac{d}{du}\big[u P_m(u)\big].
$$

The roots of $uP_m$ are −1 with multiplicity $m-d$, the d distinct transformed roots $r_1<\cdots<r_d$ in $(-1,0)$, and 0. Its derivative has one simple root in each of the d+1 gaps between successive distinct roots. The other roots of the derivative are at −1 with multiplicity $m-d-1$, accounting for its degree m. Consequently the transformed roots of $D_m f$ are exactly the gap roots. This argument from the constant polynomial also proves simplicity for each fixed-set polynomial. The initial insertion $D_0(1)=1$ is treated directly. Every later insertion has positive word length m and input degree less than m, since a word of positive length has at most m−1 internal descents.

Each gap root v solves the logarithmic derivative equation

$$
\frac{m-d}{v+1}+\sum_{j=1}^d\frac{1}{v-r_j}+\frac1v=0.
$$

Its left side is strictly decreasing in v. Implicit differentiation in $r_j$ gives a positive derivative of v, with numerator $1/(v-r_j)^2$ and denominator the sum of the reciprocals squared with their positive multiplicities. If two ordered input root vectors satisfy coordinatewise inequalities, interpolating these vectors linearly preserves strict ordering throughout. It follows that each output root is coordinatewise nondecreasing with the input roots for fixed m. Raising m by one adds $1/(v+1)>0$ throughout each gap and keeps its endpoints fixed. Each gap root therefore shifts to the right.

Swap adjacent labels so that a deletion comes immediately before a retention, in place of a retention immediately before a deletion. If the incoming word length is m, the operators on the two labels, applied from right to left, change from $D_{m+3}D_{m+1}D_m$ to $D_{m+3}D_{m+2}D_m$. Raising the middle index moves all roots right; the common final operator and every subsequent common insertion preserve their coordinatewise order. Moving all deletions as far left or right as possible proves the theorem.

**Mesh criterion.** Write $e_j$ for root j of the earliest-deletion polynomial and $l_j$ for root j of the latest-deletion polynomial, in increasing order. A single set of d−1 points strictly separating the roots of every family member exists if and only if $e_j<l_{j+1}$ for every $1\le j<d$. Indeed the j-th point must be larger than the greatest j-th root and smaller than the least (j+1)-st root. The theorem identifies these two bounds. Every nonzero nonnegative combination then has d simple negative roots by the preceding sign argument.

## A proper subfamily with every selected weight equal to one

Take k = 16 and i = 8. Select the set of indices 1 through 8, together with all 8-element subsets of the indices 6 through 16. This gives $1+\binom{11}{8}=166$ distinct sets. Let J be their sum with coefficient 1 on each. The same recurrence gives degree 23 and the exact identity

```text
5^44 L(J)(−34/5) =
−2260909626961223670904852587285695629872674350755330374065706605185972003123107077661598570377819649750000
```

Therefore J has nonreal roots. The original conjecture at this index concerns a sum over all 12,870 sets. Minimality of 16 for the proper-subfamily example has not been established.

## Four deleted letters

Ma and Wang prove their arbitrary-weight theorem for one, two and three deleted letters. Four is the first deletion count for which the same theorem could fail. It does fail at this count.

Take k = 31, S = {1,2,3,4} and T = {28,29,30,31}. For $Q=A(31,S)+1400A(31,T)$ the recurrence gives degree 57. Integer Horner evaluation certifies

$$-3\cdot10^{298}<L(Q)(-33)<-2\cdot10^{298}.$$

Thus Q has nonreal roots. This makes three the sharp uniform cutoff for the assertion that *every* nonzero nonnegative combination is real-rooted for all orders and all deletion counts up to that cutoff. Ma and Wang's separate suggested comparison for the full unweighted sum at four deletions remains possible. [Ma and Wang, Remark 1](https://arxiv.org/html/2610.03111v1#S4)

For every $4\le k\le30$ the file `edge-mesh.json` supplies strict separators for the two extreme polynomials at four deletions. Exact sign checks and the theorem above extend these separators to every deletion pattern. Thus 31 is the smallest order at which an arbitrary-weight counterexample with four deletions can occur.

## Three retained letters

The opposite edge of the same theorem is sharp as well. For k = 28 let S consist of 1 through 25 and T of 4 through 28, so exactly three barred letters survive in either case. Put $V=A(28,S)+270A(28,T)$. Degree 30 and exact integer evaluation give

$$-3\cdot10^{139}<3^{58}L(V)(-22/3)<-2\cdot10^{139}.$$

Consequently V has nonreal roots. Together with the one- and two-retained-letter theorem this makes two the sharp uniform cutoff at the retained-letter edge.

For every $3\le k\le27$ the same file gives strict separators for the two extremes with three retained letters. Hence 28 is the smallest order at which an arbitrary-weight counterexample with three retained letters can occur.

## Reproduction

Run `python verify.py` from this directory with ordinary Python 3 and assertions enabled. The script regenerates the four examples from insertion counts and evaluates all signs using integer arithmetic. At a rational point a/b with b positive it computes $b^d p(a/b)$ by homogeneous Horner evaluation. Floating-point root approximations are unnecessary for the checks.
