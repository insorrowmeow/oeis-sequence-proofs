# Which corona attachments guarantee unimodality for every base?

Let $H$ be a fixed nonempty finite simple graph. For a base graph $G$, form its corona $G\circ H$ by adjoining one private copy of $H$ to each vertex of $G$ and joining that vertex to every vertex of its copy. Write $I(G;x)$ for the ordinary independence polynomial.

**Theorem.** The coefficients of $I(G\circ H;x)$ are unimodal for every finite base graph $G$ if and only if $H$ is a complete graph with one edge deleted. For every other $H$ and every $q\ge2$, there is a connected base $G$ for which $I(G\circ H;x)$ has at least $q$ regions of local maxima separated by strictly lower coefficients. A region of local maxima may be a plateau.

Levit and Mandrescu proved the positive direction and the analogous characterization for universal palindromicity. The particular universal-unimodality conjecture for $H=K_1$ had already been refuted by Lucas Baker. This note proves the necessity for general fixed $H$ and the unbounded number of peaks. The quantifier “fixed $H$, every $G$” allows the size of $G$ to depend on $H$. [Levit–Mandrescu, Theorems 4.3 and 4.5](https://doi.org/10.1016/j.dam.2015.09.021) · [Baker's announcement](https://www.linkedin.com/posts/tesuji_levit-mandrescu-counterexample-activity-7487528446403768320-b1pc)

Put $B(x)=I(H;x)$, $b=B(1)$, and $\mu=B'(1)/b$. The equality $\mu=1$ reads $\sum_{j\ge2}(j-1)b_j=1$, where $b_j=[x^j]B$. It forces $b_2=1$ and $b_j=0$ for $j\ge3$. Equivalently there is exactly one nonedge of $H$. The converse follows immediately by counting independent pairs.

There is also a direct proof of sufficiency. If $H=K_h-e$, then $B=1+hx+x^2$. For a base with $n$ vertices and independent-set counts $s_k$, the corona polynomial is $\sum_k s_k x^k B^{n-k}$. Each summand has coefficients symmetric about $n$ and unimodal. Indeed $B$ has these properties about degree one, and products preserve symmetric unimodality: any symmetric unimodal coefficient array is a nonnegative combination of constant arrays on nested centered intervals, and the convolution of two interval arrays is symmetric and unimodal. Shifting the powers of $B$ by $x^k$ puts all their centers at $n$. Summation gives the assertion, including the empty base.

Suppose $\mu\ne1$. Write $L=\mathrm{lcm}(1,\ldots,q)$. For $i=1,\ldots,q$ take $c_i=b(2^i-1)$ and $r_i=mL/i$. Let $G$ be the complete join of the $q$ graphs $r_i K_{c_i}$, where $m$ is a positive integer to be chosen. All of these graphs are nonempty and $q\ge2$, so their join is connected. Write $n=\sum_i c_i r_i$, a fixed constant times $m$.

An independent set of a join meets at most one of its branches. Conditioning on the chosen vertices of the base yields

$$
I(G\circ H;x)=\sum_{i=1}^q F_i(x)-(q-1)B(x)^n,\qquad
F_i(x)=B(x)^{n-r_i}\bigl(B(x)+c_i x\bigr)^{r_i}.
$$

All $F_i(1)$ have the same value $T=b^n2^{mL}$. Regard the coefficients of $F_i/T$ as probabilities of a nonnegative integer random variable $X_i$. By the factorization defining $F_i$, this is a sum of $n$ independent variables, each supported on $[0,d]$ for $d=\max(1,\alpha(H))$. Hence $\operatorname{Var}(X_i)\le nd^2=O(m)$. Its mean is

$$
\mathbb E X_i=n\mu+r_i(1-\mu)\frac{c_i}{b+c_i}
        =n\mu+mL(1-\mu)\frac{1-2^{-i}}i.
$$

The last fraction is the average of $1/2,1/4,\ldots,1/2^i$, so it strictly decreases with $i$. Therefore the means divided by $m$ are $q$ distinct constants. Choose disjoint closed intervals of a fixed small positive radius about these constants, with a gap of positive length between consecutive intervals. Scale all intervals by $m$.

In its own interval, the coefficient mass of $F_i/T$ tends to one by Chebyshev's inequality. The coefficient mass of the correction $(q-1)B^n/T$ over its entire support is $(q-1)2^{-mL}$. Consequently each interval contains at least one coefficient of $I(G\circ H;x)/T$ of order $\ge c/m$ for a fixed $c>0$. Inside each gap take its middle third. It is at distance at least a positive constant times $m$ from every mean. The total mass there is at most $O(1/m)$, by Chebyshev for each of the $q$ branches. Its $\Theta(m)$ possible indices thus include one with coefficient $O(1/m^2)$. For all large enough $m$, the alternating high and low coefficients show that the original coefficient sequence has at least $q$ separated regions of local maxima. This proves the theorem.
