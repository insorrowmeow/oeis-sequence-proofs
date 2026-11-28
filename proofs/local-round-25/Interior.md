# A certificate from 19 interior lattice counts

Consider the rank-two matroid with parallel class sizes 3, 561 and 600. Let
$P$ be its independence polytope and $H$ its Ehrhart $h^*$-polynomial.
The polytope has dimension 1164 since it contains the origin and every unit
vector. Its defining constraints are nonnegative coordinates, class sums
at most 1 and total sum at most 2. This follows from the matroid independence
polytope theorem. In these coordinates an interior lattice point of $tP$
has positive coordinates, class sums at most $t-1$ and total sum at most
$2t-1$.

The first dilation containing an interior lattice point is $t=601$.
The largest class alone requires $t-1\ge600$, and the all-ones vector
works for $t=601$. Ehrhart–Macdonald reciprocity gives

$$
\sum_{t\ge1}L^\circ(t)z^t
=\frac{z^{1165}H(1/z)}{(1-z)^{1165}}.
$$

The reciprocity theorem used here is also stated in Ferroni's thesis. [Ferroni, Theorem 2.1.7](https://amsdottorato.unibo.it/id/eprint/9945/1/FerroniRivetti_Luis_tesi.pdf#page=43)

In particular the degree is 564. To compute its leading 19 coefficients,
put $t=601+j$ for $0\le j\le18$ and subtract 1 from every coordinate.
The new variables are nonnegative with total sum at most $T=37+2j$.
The size-three class constraint holds automatically. For the other classes
the smallest violating sums are $j+1$ and $j+40$, whose sum exceeds $T$.
The two sets of violations are disjoint. Stars and bars gives the formula

$$
L^\circ(601+j)=\binom{1164+T}{T}-V(600,j+1)-V(561,j+40),\qquad
V(c,m)=\sum_{u=m}^T\binom{c-1+u}{u}\binom{1164-c+T-u}{T-u}.
$$

Writing $H(x)=\sum h_i x^i$, reciprocity therefore gives

$$h_{564-j}=\sum_{i=0}^j(-1)^i\binom{1165}{i}L^\circ(601+j-i).$$

Let $r_i$ denote the negatives of the 564 complex roots of $H$, with
multiplicity, and let $\ell=h_{564}=L^\circ(601)>0$. For $k\le18$, the
coefficient of degree $564-k$ in the monic polynomial whose roots are
$\ell r_i$ is $C_k=(-1)^k h_{564-k}\ell^{k-1}$ for $k\ge1$.
Compute the power sums $S_k=\sum_i(\ell r_i)^k$ using Newton's identities

$$S_0=564,\qquad S_k=-kC_k-\sum_{b=1}^{k-1}C_b S_{k-b}.$$

Take $W(x)=(x-170)(x-300)(x-400)(x-520)(x-661)$. If the roots were real,
$D=\sum_i r_i^8 W(r_i)^2$ would be a sum of nonnegative real numbers.
Expanding $\prod_{z\in\{170,300,400,520,661\}}(x-z\ell)^2=\sum_{b=0}^{10}p_b x^b$
instead gives the following exact rational bounds by integer arithmetic:

$$-842\cdot10^{39}<D=\ell^{-18}\sum_{b=0}^{10} p_b S_{8+b}<-841\cdot10^{39}.$$

Thus $H$ has a nonreal root. This computation uses no other coefficients
of $H$. Run `python moments.py` to check the interval using the Python
standard library. In `Interior.lean`, the Lean kernel checks the integer
recurrences, the sign and both bounds with `decide`. Both inequalities use
no axioms. The identification of these quantities with root power sums
uses the geometric counting argument, Ehrhart–Macdonald reciprocity and
Newton's identities as stated above.
