# Minimum order and an infinite family for Levit–Mandrescu Conjecture 6.2

In *On the independence polynomial of the corona of graphs*, Discrete Applied Mathematics 203 (2016), 85–93, Conjecture 6.2 asks whether real-rootedness of $I(H;x)+x$ implies real-rootedness of $I(H;x)$ for every finite simple graph $H$. The authors verify the case $\alpha(H)\le2$ and give examples in the opposite direction. The earlier preprint *On f-Symmetries of the Independence Polynomial* treats related unimodality questions and omits Conjecture 6.2. Searches by conjecture number, title, exact formulation, adding a universal vertex, and the witness polynomial located no public prior resolution of the stated implication. This search does not establish priority. [Journal DOI](https://doi.org/10.1016/j.dam.2015.09.021) · [Full text, §6](https://www.academia.edu/82592792/On_the_independence_polynomial_of_the_corona_of_graphs) · [Bibliographic record](https://cris.biu.ac.il/en/publications/on-the-independence-polynomial-of-the-corona-of-graphs/)

## Two certificates

The graph with edge set $02,12,13,04,14,34,45,26,07,17,27,37$ on vertices $0,\ldots,7$ has independence polynomial

$$P(x)=1+8x+16x^2+10x^3+2x^4.$$

At $-2$ its value, first derivative and second derivative are $1,0,8$. Therefore $P'^2-PP''=-8$ there, contradicting the Laguerre inequality for real-rooted polynomials. Yet $P+x=(x+1)(1+2x(x+2)^2)$ has four distinct real roots. The cubic factor has signs $-,+,-,+$ at $-3,-2,-1,0$ and is nonzero at $-1$.

The eight-edge example is a triangle with vertices $4,5,7$, a path $7,3,2,6$ attached at $7$, and two leaves $0,1$ attached at $6$. Separating independent sets by whether $7$ is occupied gives its polynomial directly. When $7$ is excluded, the edge $45$ yields $1+2x$ and the remaining tree yields $(1+x)^2(1+2x)+x(1+x)$, by distinguishing the vertex $6$. When $7$ is included, vertices $3,4,5$ are excluded and the remaining star on $6$ and its three leaves yields $(1+x)^3+x$. Hence

$$P_5=(1+2x)\big((1+x)^2(1+2x)+x(1+x)\big)+x\big((1+x)^3+x\big)=1+8x+20x^2+17x^3+5x^4.$$

At $-3/2$, its Laguerre expression is $-321/16$. The shifted polynomial factors as $(1+x)^2(1+7x+5x^2)$. Its quadratic factor has discriminant 29.

## Minimum order and all polynomials there

The standalone verifier checks all labelled graphs through order seven. On $m$ vertices it stores the integer $I(G;128)$. Every coefficient is at most $\binom{7}{3}=35$, so its base-128 digits are precisely the coefficients. Given a graph $J$ on $m-1$ vertices and a set $U$ of nonneighbors of a new vertex, the resulting graph has polynomial $I(J;x)+xI(J[U];x)$. The verifier computes all these numbers using the same identity recursively for induced subgraphs. It tests each distinct polynomial with exact rational Sturm remainders, treating repeated roots by the degree of the squarefree part. The counts of distinct polynomials from orders zero through seven are $1,1,2,4,9,21,54,152$. None is a counterexample. [Minimum-order verification](minimal.py)

To classify graphs of order eight, a second program constructs all graph isomorphism types up to order seven by adding one vertex. It identifies graphs by minimizing their adjacency encoding over the permutations within each group of vertices that have the same degree and multiset of neighbor degrees, after putting these groups in canonical order. This is a complete isomorphism invariant. It extends each of the 1,044 representatives of order seven by every possible neighborhood. The base-128 encoding remains valid since the largest possible coefficient is 70. Canonicalization of precisely the counterexamples yields the complete table. [Order-eight verifier](eight_types.py)

| Coefficients in ascending degree | Nonisomorphic graphs | Edges |
|---|---:|---:|
| $1,8,16,10,2$ | 146 | 12 |
| $1,8,18,13,3$ | 42 | 10 |
| $1,8,19,15,4$ | 14 | 9 |
| $1,8,20,17,5$ | 1 | 8 |

There are 203 minimum-order graphs. The unique graph of minimum edge count among these is the eight-edge unicyclic example above.

## Infinitely many connected examples

For each positive integer $t$, replace every vertex of the first witness $H$ by a clique of size $t$. Add all edges between replacement cliques corresponding to adjacent vertices. Its polynomial is $P(tx)$, since each selected vertex of an independent set has $t$ choices of representative. Now join $k$ further, pairwise adjacent universal vertices to this graph. Its polynomial becomes $P(tx)+kx$. For $k=0$ it has nonreal roots. For $k=t$ it has only real roots. Therefore the graph at the last step immediately preceding the first real-rooted polynomial gives a connected counterexample with between $8t$ and $9t-1$ vertices. The orders are unbounded.

For an explicit index, put

$$D(s)=-27s^4-424s^3+404s^2+256s-172.$$

The discriminant in $x$ of $P(x)+sx$ is $4D(s)$, as follows either by the quartic discriminant or the resultant with its derivative. There are two positive zeros of $D$. Indeed the signs of its descending coefficients give at most two by Descartes' rule, while $D(49/100)<0$, $D(1/2)>0$, $D(1)>0$, and the leading term is negative. Let $\theta$ be the first zero. Then $49/100<\theta<1/2$. For $0\le s\le1$ we have $(P+sx)(-1/2)=-1/8-s/2<0$ and $(P+sx)(0)=1$, so there are at least two distinct real roots, using the positive limit at negative infinity. Off the discriminant locus, a negative discriminant gives one nonreal conjugate pair, and a positive one gives no such pair because there are already real roots. At $s=\theta$ real-rootedness follows by continuity from above. The desired witness index is thus $k=\lceil t\theta\rceil-1$.
