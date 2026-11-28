# A first-order obstruction under subdivision of bridges

Suppose a tree $T$ of order $2m+1\ge3$ has bipartition sizes $m+1,m$. Set $\epsilon(v)=1$ in the larger class and $-1$ in the smaller. Let $B$ contain the vertices $v$ for which every component of $T-v$ has even order. Then

$$
[e_3 e_2^{m-1}]X_T=\sum_{v\in B}\epsilon(v)2^{\deg v}-1. \tag{1}
$$

To see this, evaluate at the three colours $(1,-1,t)$. The elementary generators at this alphabet are $e_1=t,e_2=-1,e_3=-t$ and $e_j=0$ for $j>3$. Thus the coefficient of $t$ is $(-1)^m$ times the sum of the coefficients of $e_1 e_2^m$ and $e_3 e_2^{m-1}$. The first coefficient equals one: the two distinct proper two-colourings give $(xy)^m(x+y)$ at $(x,y,0)$. On the other hand, to supply $[t]$ a unique vertex must receive the third colour. On an odd component of its complement the two remaining colourings cancel. On even components both orientations have the same sign. The original bipartition, restricted to the complement, therefore gives the sign of every one of the $2^{\deg v}$ colourings. The number assigned the negative colour in that original orientation is $m$ or $m-1$ according as $v$ lies in the majority or minority class. Multiplication by $(-1)^m$ and subtraction of one prove (1).

On each old edge $e$ let $o_e$ be the endpoint on the odd side of $T-e$. Insert any $2k_e$ vertices on that edge. Their combined contribution to the sum in (1) is $4k_e\epsilon(o_e)$. Indeed the old cuts at original vertices retain their parity, and each inserted pair adds one vertex to each bipartition class. Starting from the even side of the subdivided edge, exactly the first, third and subsequent odd-positioned inserted vertices have two even branches. All are in the class of $o_e$ and have degree two. Thus the coefficient for the new tree is the old coefficient plus $4\sum_e k_e\epsilon(o_e)$, with the exponent of $e_2$ adjusted to the new order. In particular extending an edge at a minority leaf by enough pairs eventually yields a negative coefficient, irrespective of the rest of the tree.

The certificate [Bridge.lean](Bridge.lean) verifies the related transfer identity for arbitrary first-order colour states on either side of a bridge. If $a_+,a_-$ are the constant weights on the left with the endpoint fixed to $1,-1$, and $b_+,b_-$ the corresponding weights on the right, write $F_k=[t]X(1,-1,t)$ after inserting $2k$ vertices. Then

$$
(-1)^k F_k=F_0+2k(a_+b_+-a_-b_-).
$$

Rerooting along one extra edge sends the three endpoint polynomials $(U,V,W)$ to $(V+W,-U-W,t(U+V))$, discarding powers $t^2$ and higher. Joining the roots sums products over all unequal endpoint colours. This is precisely the recurrence checked by Lean. The identification with graph colourings and (1) is given above.

[Independent check](check_coefficients.py) computes (1) against Stanley's signed spanning-subgraph expansion and Newton's identities on all 170 balanced unlabelled trees at the five odd orders from 3 through 11. It additionally checks simultaneous subdivisions of every one of those trees. The test misses some important examples when used by itself: it gives a positive value of 171 on the 141-vertex tree discussed in the [two-hub result](Two-hub-coefficient.md).
