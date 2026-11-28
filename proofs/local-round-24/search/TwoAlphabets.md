# Negative coefficients supported on two part sizes

Among the 289 trees of maximum degree four through order 38 that have every connected partition type, 280 have a negative coefficient of the form $[e_2^a e_3^b]X_T$. Each of the other nine has a negative $[e_3^a e_4^b]X_T$. The census handles all remaining trees in the range by a missing connected partition. These are finite counts. [Census and data](Search.md)

## Exact extraction

Fix $q<r$ from either pair and put $B=2^{2n+2}$. Specialize $e_q=1$, $e_r=B$ and all other positive-degree elementary functions to zero. Homogeneity gives a signed base-$B$ expansion in which the digit at $B^b$ is $[e_q^{(n-rb)/q}e_r^b]X_T$ whenever the exponent is a nonnegative integer. Other digits vanish.

To bound the digits, use $\sum_{s\ge1}(-1)^{s-1}p_s z^s/s=\log(1+\sum_{j\ge1}e_jz^j)$. The sum of the absolute elementary coefficients of $p_s$ is bounded by $s[z^s](-\log(1-\sum_{j\ge1}z^j))=2^s-1$. Each edge subset of an $n$-vertex tree contributes a product of power sums with total index $n$, and there are $2^{n-1}$ subsets. Hence every digit has absolute value strictly less than $2^{2n-1}$. Taking the centered remainder modulo $B$ therefore recovers every signed digit exactly. [Stanley's edge-subset formula](https://math.mit.edu/~rstan/pubs/pubfiles/100.pdf)

For efficient evaluation, each component of size $s$ contributes $h_s=(-1)^{s-1}p_s$, incorporating the signs of its $s-1$ retained edges. Newton's identity gives

$$
h_s=s(\mathbf1_{s=q}+B\mathbf1_{s=r})-h_{s-q}-Bh_{s-r},\qquad h_j=0\ \ (j\le0).
$$

Root the tree and keep a table indexed by the size of the unfinished root component. When joining a child, deleting the joining edge closes its component with weight $h_s$. Keeping the edge merges the two unfinished components. This accounts uniquely for every edge subset. Run `python -B two_alphabets.py` to reproduce the counts and the example below. [Implementation](two_alphabets.py)

## Where the three-colour test stops

On Tang, Wang and Wang's published 23-vertex tree $G_{10}$, the substitution $(e_1,e_2,e_3)=(0,33,74)$ gives $4\,839\,112\,505\,225\,280\,810>0$. Its coefficient $[e_3 e_2^{10}]X_T$ is also positive, equal to 5. However $[e_3^5 e_4^2]X_T=-1268$, whereas $[e_3 e_4^5]X_T=1269$. Thus this particular three-colour substitution cannot establish the conjecture for all trees. In the census it gives a nonnegative value on 62 of the 289 trees with every connected partition type. [Published example, §6](https://arxiv.org/html/2610.39481v1#S6) · [Three-colour proof](../separated/Proof.md)
