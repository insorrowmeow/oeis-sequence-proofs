# Stretching one edge in any fixed nonpath tree

**Theorem.** Let $T$ be any finite tree other than a path and choose any edge. Subdividing that same edge sufficiently many times always gives a tree with a negative elementary coefficient in its chromatic symmetric function. The bound and coefficient below depend only on the orders of the two end pieces.

Extend the chosen edge in both directions while the current terminal vertex has degree two. The resulting maximal path has two endpoints, each either a leaf or a vertex of degree at least three. Its endpoints and everything attached outside the path form two rooted end trees of orders $u\ge v$, including the respective endpoints. Thus $u\ge3$, and every branch at either endpoint off the path has at most $u-2$ vertices. If the extended path has $L$ edges after subdivision, the new tree has $n=u+v+L-1$ vertices. Set $q=u-1$ and $r=q-1$. Then

| End orders | Sufficient order | Exact coefficient |
|---|---|---|
| $u>v$ | $n\ge q^2+q+1$ | $[e_{n-q^2}e_q^q]X_T=-r^{q-1}(n-q^2)$ |
| $u>v$, $q\mid n$ | every $L\ge1$, $m=n/q$ | $[e_q^m]X_T=-q r^{m-2}$ |
| $u=v$ | every $L\ge1$ | $[e_{n-q}e_q]X_T=-n$ |
| $u=v$ | $n\ge 3q+1$ | $[e_{n-2q}e_q^2]X_T=(1-2q)(n-2q)+2q$ |

Here $X_T$ in the table denotes the function of the subdivided tree. All entries are strictly negative. Each edge of every fixed nonpath tree therefore has only finitely many individually $e$-positive subdivisions. The one-edge hypothesis matters even for three-legged spiders. The family $S(m+1,m,1)$ has two legs growing together and is $e$-positive for every $m\ge1$. The original degree-four conjecture leaves unrestricted how many lengths grow together. [Tom, Remark 3.5 and references](https://arxiv.org/html/2409.12934v2#S3)

One can choose a smaller $q\ge2$. Write $M$ for the largest number of vertices in any single branch attached to either endpoint off the path. If $M<q$ and $v\le q<u\le2q$, the first formula holds already for $n\ge q^2+u$. If $M<q<\min(u,v)$, then $[e_{n-q}e_q]X_T=-n$ for **every** $L\ge1$, even when $u\ne v$.

For the all-length formula, deleting an edge inside an end branch leaves one side of order at most $M<q$, while the other has more than $q$ vertices. Each connector edge has at least $\min(u,v)>q$ vertices on both sides. Thus no edge cuts off $q$ vertices. In the two-part specialization, a split could contribute only by giving two whole components of orders $q$ and $n-q$. The sole surviving edge set is the full tree, whose signed power sum has coefficient $-n$ at $e_{n-q}e_q$ since $n-q>q$. This also follows from the large-part extraction formula at $k=1$.

For the rectangular coefficient in the second row specialize only $e_q=1$. As in the reduction below, all edges inside off-path branches must stay. With $q<u\le2q$ and $v\le q$, a cut can occur only at the multiples of $q$ of cumulative weight, namely $2q,3q,\dots,(m-1)q$. Each subset of these $m-2$ edges is allowed, including the empty set. If it contains $t$ cuts, the resulting $t+1$ blocks have product of signed values $q^{t+1}(-1)^{m-t-1}$. Summing gives $q(-1)^{m-1}(1-q)^{m-2}=-q r^{m-2}$. This proof applies to the optimized $q$ as well, and includes the boundary $n=q^2+q$ of the first row.

**Necessary conditions on every maximal chain.** In any $e$-positive nonpath tree of order $n$, take any maximal path whose internal vertices have degree two. For its end orders $u\ge v$ one must have

$$
u>v,\qquad u-1\nmid n,\qquad u(u-1)>n.
$$

Indeed, the equal-end row excludes $u=v$, and the rectangular row excludes divisibility by $u-1$. The first row covers $n>u(u-1)$, while equality is divisible by $u-1$. This criterion applies to each tree separately even if several of its chain lengths vary.

## Reduction to a path with weighted endpoints

Fix $k$ and let $b=n-qk\ge\max(u,v)=q+1$. Specialize $e_q=1$, $e_b=t$ modulo $t^2$, and all other positive elementary generators to zero. By homogeneity, the linear term equals $[e_b e_q^k]X_T$. A nonempty component with fewer than $q$ vertices contributes zero to Stanley's signed edge-subset expansion: its power sum is homogeneous of positive degree less than both $q$ and $b$. Cutting any edge in a branch off the maximal path would leave such a component somewhere in that branch. All edges in all these branches are therefore forced to be kept. The two endpoint blocks can be treated as vertices of weights $u$ and $v$, and every interior path vertex has weight one. A block of $s$ original vertices retaining all its edges contributes $H_s=(-1)^{s-1}p_s$, with its original weight and sign. [Stanley's edge-subset expansion](https://math.mit.edu/~rstan/pubs/pubfiles/100.pdf)

Use the [large-part extraction formula](Two-hub-coefficient.md#extracting-one-large-part), valid for $q\ge2$. The distinguished connected block is an interval of this weighted path. If it misses $qi$ vertices, its left and right omitted segments must each have size divisible by $q$ for nonzero weight at $t=0$. Let $Q_w(x)$ be the series of possible prefix contributions from an endpoint of weight $w$, measured in groups of $q$ vertices. Its constant is one. A nonempty prefix of order $qj$ exists exactly when $qj\ge w$, as long as it does not reach the other endpoint. In any pair of prefix and suffix with total at most $qk$, each segment fits and the two are disjoint: the remaining weight is at least $b\ge\max(u,v)$, so each prefix can stop before the other endpoint, and a positive remaining interval always exists. Conversely, every nonzero pair determines its interval uniquely. The coefficients of $W=Q_uQ_v$ through order $k$ thus count the omitted forests, without requiring one fixed edge inside all the distinguished blocks.

Write $U=\lceil w/q\rceil$. For a nonempty prefix of size $qj$ and $j\ge U$, the path beyond its endpoint block has $qj-w$ vertices. In a nonzero edge subset, the tail past the first cut can have $qh$ vertices for $0\le h\le j-U$; $h=0$ keeps the whole prefix. That tail has the ordinary path value $P_h$ with $P_0=1$ and $P_h=qr^{h-1}$ for $h>0$. The block containing the endpoint consequently has signed value $q(-1)^{j-h-1}$. These values follow from the path generating function and logarithm identity derived in the linked extraction proof. Since $\sum_{h=0}^d(-1)^hP_h=(-r)^d$, one obtains

$$
Q_w(x)=1+\frac{q(-1)^{U-1}x^U}{1-rx}.
$$

Put $P(x)=(1+x)/(1-rx)$. If $w\le q$ then $Q_w=P$, and if $q<w\le2q$ then $Q_w=P(1-qx)$. The same argument needs only branches of order less than $q$ and $b\ge\max(u,v)$. These observations give the smaller-$q$ version stated above. The extraction formula, with $F=W/(1+x)$ and $H=F/(1+x)$, gives the desired coefficient as $b[x^k]F-q[x^{k-1}]H$.

If $u>v$ there is one factor $(1-qx)$ in $W=P^2(1-qx)$. At $k=q$, expanding $(1-rx)^{-2}$ gives

$$
[x^q]F=r^{q-2}\big((q+1)r^2+(1-q)qr-q(q-1)\big)=-r^{q-1},\qquad
[x^{q-1}]H=r^{q-2}\big(qr-q(q-1)\big)=0.
$$

If $u=v$, then $W=P^2(1-qx)^2$. At $k=2$ the corresponding coefficients are

$$
[x^2]F=3r^2+2r(1-2q)+q^2-2q=1-2q,\qquad [x]H=2r-2q=-2.
$$

For the two formulas obtained by prefix extraction, the order thresholds in the table are precisely $b\ge u$. Substitution proves these identities, and $b\ge q+1$, $q\ge2$ give their signs.

## Relation with earlier results

Dahlberg, She and van Willigenburg already give the exact identity for the special spider $S(a,1,1)$ in §6. It is the $u=3,v=1,q=2$ case here. Wang and Wang obtained upper bounds for three-legged spiders and classified broom graphs. [Dahlberg, She and van Willigenburg](https://personal.math.ubc.ca/~steph/papers/Tree-e-positivity-final.pdf) · [Wang and Wang](https://arxiv.org/abs/2112.06619)

For every fixed tree with a vertex of degree at least four, qualitative eventual nonpositivity under subdivision of any one edge also follows from Tom's Lemma 3.12. Indeed, remove the same degree-four-or-higher vertex in each subdivision. Only one branch grows. Eventually it is the largest. The second largest branch has fixed order $b_0$, and the sum $c$ of all smaller branch orders is fixed with $c\ge2$. Tom's hypothesis $n\ge\lceil b_0/(c-1)\rceil(b_0+1)$ eventually holds. This earlier argument proves that some partition type is missing. The formulas above identify the negative coefficient itself and give its exact value. They also apply at degree three, including configurations with $c=1$. Priority for these uniform formulas has not been established. [Tom, Lemma 3.12](https://arxiv.org/html/2409.12934v2#S3) · [Li, Theorem 4.1 for general coefficient formulas](https://arxiv.org/html/2503.09484v2#S4)

The reduction from arbitrary trees to weighted paths and the interval counting argument are the written proof. The Lean files check the coefficient simplifications and signs. For the rectangular coefficient they also sum over all compositions of $m$ whose first part is at least two, proving the identity for arbitrary $m\ge2$ and $q\ge2$. The independent edge-subset program checks 2,108 instances, including the improved thresholds. [Scalar identities](Subdivision.lean) · [All composition sizes in Lean](UniformSubdivision.lean) · [Computational checks](check_subdivision.py) · [Edge-subset recurrence](marczyk.py)
