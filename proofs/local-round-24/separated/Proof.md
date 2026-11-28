# A three-colour test for trees with separated forks

Take a finite unrooted tree whose vertices have degree one or three, with at least one degree-three vertex. Call its degree-three vertices forks. Replace each edge leading to a leaf by a path of at least three edges and each edge between two forks by a path of at least eight edges. Choose a set of forks and attach one extra leaf directly to each chosen fork. All path lengths may be chosen separately.

**Theorem.** On the resulting tree $T$, the sign of $X_T(2,-1+6i,-1-6i,0,\ldots)$ equals $(-1)^m$, where $m$ counts the chosen forks. In particular, for odd $m$ there is a negative elementary coefficient in $X_T$. Both the number of forks and the length of each path are unbounded.

For example, connect two forks by eight edges and attach two paths of three edges to each fork. Attaching one additional leaf directly to the first fork gives a 22-vertex tree covered by the theorem. Increasing any of the five path lengths preserves the conclusion.

## Proof

Write $x=(2,-1+6i,-1-6i)$. Then $e_1(x)=0$, $e_2(x)=33$, $e_3(x)=74$, and all higher elementary functions vanish. Thus a negative value of $X_T(x)$ proves the assertion about coefficients. We compute this value from the definition, which sums the product of the colour weights over all proper colourings. [Stanley's definition](https://math.mit.edu/~rstan/pubs/pubfiles/100.pdf)

For a forest growing from a parent of prescribed colour, store its three compatible sums as $(a,b+ic,b-ic)$, encoded by $(a,b,c)$. The empty forest has message $\mathbf{1}=(1,1,0)$. Placing independent branches side by side multiplies their sums in each colour. This gives the bilinear product

$$
(a,b,c)\star(A,B,C)=(aA,bB-cC,bC+cB).
$$

Inserting one path vertex amounts to summing over its two permitted colours with their weights. The message operator and the unconstrained final-root functional are

$$
F(a,b,c)=(-2b-12c,\ 2a-b-6c,\ c-6b),\qquad J(a,b,c)=2a-2b-12c.
$$

An attached leaf at a chosen fork multiplies the message by $\ell_1=F\mathbf{1}=(-2,1,-6)$. At an unchosen fork the factor is $\ell_0=\mathbf{1}$.

Let $C$ consist of the nonzero combinations with nonnegative integer coefficients of the three vectors

$$
g_0=F^3\mathbf{1}=(82,181,-198),\quad
g_1=Fg_0=(2014,1171,-1284),\quad
g_2=Fg_1=(13066,10561,-8310).
$$

The identity $Fg_2=148g_0+33g_1$ implies $F(C)\subseteq C$. Two further finite checks suffice.

1. For both $d=0,1$ and all $0\le i\le j\le2$, the vector $(-1)^d F^8(\ell_d\star g_i\star g_j)$ is a strictly positive integral combination of the three generators. All twelve coefficient triples and their checked identities appear in theorem `fork_certificate`. [Table and proof](Cone.lean)
2. For both $d=0,1$ and all ordered triples $i,j,k\in\{0,1,2\}$, one has $(-1)^dJ(\ell_d\star g_i\star g_j\star g_k)>0$. Theorem `end_certificate` checks all 54 inequalities by kernel reduction. [Root check](SeparatedTrees.lean)

Root the original tree at any fork. Each terminal branch gives $F^{3+t}\mathbf{1}\in C$. At any later fork, apply the first check and bilinearity to combine its two child messages, then use invariance under $F$ for the additional path length beyond eight. It follows inductively that each message belongs to $C$ after multiplication by $(-1)$ for every chosen fork below it. At the root the second check and trilinearity give $(-1)^m X_T(x)>0$. This proves the theorem.

## Formal statement and scope

In Lean the recursive type `Branch` describes terminals and binary forks, and `tree` joins three such branches at a root. Choosing any fork as root gives exactly this recursive description of the specified unrooted trees. The file enumerates lists of proper three-colour assignments to its forest, proves the evaluation formula from those assignments in `proper_coloring_sum`, and then derives `separated_not_ePositive`. An elementary-positive symmetric function specializes to a sum of elementary monomials with nonnegative integer coefficients on three variables, the property ruled out by this last theorem. The identification with the usual unrooted graph wording is the rooting argument above. [Direct colouring proof](Colorings.lean)

The three-colour argument uses the specialization and invariant-cone method also employed for caterpillars by Tang, Wang and Wang. Their theorem already handles every caterpillar of degree at least four. The argument here allows arbitrary branching shapes subject to the displayed subdivision and parity conditions. Priority for this particular family and sign formula has not been established. [Tang, Wang and Wang](https://arxiv.org/abs/2610.39481)
