# Projecting a tree's chromatic symmetric function onto divisible parts

Let $d$ be a positive integer. Define the ring homomorphism $\Pi_d$ on the elementary generators by $\Pi_d(e_{dj})=e_j$ and $\Pi_d(e_i)=0$ when $d\nmid i$. Thus the coefficient of $e_\lambda$ in $\Pi_d X_T$ is exactly the coefficient of $e_{d\lambda}$ in $X_T$.

**Proposition.** Let $T$ be a tree on $dm$ vertices. Mark each edge whose removal gives two components with orders divisible by $d$. Remove every marked edge, then contract each remaining component $B$ to one vertex of weight $w(B)=|B|/d$. Denote the resulting weighted tree by $(Q,w)$ and put $r=|V(Q)|$. If $[dX]$ denotes the substitution $p_j\mapsto d p_j$, then

$$\Pi_d X_T=(-1)^{m-r}X_{Q,w}[dX].$$

Here $X_{Q,w}$ sums $\prod_{v\in V(Q)}x_{\kappa(v)}^{w(v)}$ over the proper colorings $\kappa$ of $Q$.

**Proof.** The generating series $E(t)=\sum_{i\ge0} e_it^i$ satisfies $\log E(t)=\sum_{j\ge1}(-1)^{j-1}p_jt^j/j$. Applying $\Pi_d$ gives $\log E(t^d)$. Comparing coefficients gives $\Pi_d(p_i)=0$ for $d\nmid i$ and $\Pi_d(p_{dj})=d(-1)^{(d-1)j}p_j$.

For a cut set $C\subseteq E(T)$, let $\lambda(C)$ be the component orders of $T-C$. Inclusion–exclusion on monochromatic edges gives $X_T=\sum_C(-1)^{dm-\ell(\lambda(C))}p_{\lambda(C)}$. If each component has order divisible by $d$, either shore of every edge in $C$ is a union of these components, so $C$ consists of marked edges. Conversely, root the tree at any vertex. The component at the root after removing all marked edges has size $dm$ minus a sum of sizes of divisible descendant subtrees. Each other component is itself a divisible descendant subtree minus smaller divisible descendant subtrees. Each size is therefore divisible by $d$. Restoring some marked edges joins only components of divisible order. This proves that precisely the subsets of the marked edges survive the projection.

Each surviving cut of $T$ corresponds to a cut of $Q$ with the same number $l$ of components. The component weights in $Q$ are the original component sizes divided by $d$. After projection the term acquires the factor $d^l$ and sign $(-1)^{dm-l+(d-1)m}=(-1)^{m-l}$. The corresponding weighted inclusion–exclusion term for $Q$ has sign $(-1)^{r-l}$. Substituting $[dX]$ multiplies it by $d^l$, giving the stated formula. ∎

**Uniform blocks.** If some cut has $m$ components of order $d$, all marked edges must be cut. Indeed, every component of the full marked cut has order at least $d$, so it has at most $m$ components. It refines the given cut, which already has $m$ components. Consequently $r=m$, the uniform cut is unique, and $\Pi_d X_T=X_Q[dX]$. For $d=2$ these uniform partitions are exactly perfect matchings. In particular, all coefficients with even parts in a perfectly matched tree depend only on its matching contraction.

**What this tests.** A negative elementary coefficient of the projection disproves $e$-positivity of the original tree. Conversely, if the unweighted uniform quotient $Q$ is $e$-positive, so is the projection: $e_j[dX]=\sum_{a_1+\cdots+a_d=j}e_{a_1}\cdots e_{a_d}$ with $e_0=1$. As an example of the restriction, replace each of the vertices of a path on $k\ge3$ vertices by its own three-vertex path, joining the middle vertices of consecutive copies. The new tree has maximum degree four. Its uniform quotient at $d=3$ is the original path. Since paths are $e$-positive, *every* coefficient indexed exclusively by multiples of three is nonnegative in this family.

The projection identity is a deduction from the power-sum formula. This note makes no priority claim and gives no proof of the full degree-four conjecture. For the underlying inclusion–exclusion formula and path example, see Richard P. Stanley, *A symmetric function generalization of the chromatic polynomial of a graph* (1995), [article](https://doi.org/10.1006/aima.1995.1020).
