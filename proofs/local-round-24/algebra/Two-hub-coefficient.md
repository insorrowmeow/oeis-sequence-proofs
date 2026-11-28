# A negative elementary coefficient for separated branching regions in trees

This is a partial result on the Dahlberg–She–van Willigenburg conjecture. It supplies a negative coefficient on the two-degree-four tree in Figure 1 of Horňák, Marczyk and Woźniak. The figure labels internal vertices of degree two, so its pictured edge lengths 24, 72 and 36 correspond to paths of 25, 73 and 37 edges. The authors state that this tree admits a connected partition of every type. Its non-$e$-positivity therefore cannot be concluded merely by exhibiting a missing type. [Original conjecture](https://personal.math.ubc.ca/~steph/papers/Tree-e-positivity-final.pdf) · [Original figure, printed p. 27, PDF page 28](https://hereditarnia.ics.upjs.sk/data_files/1297834445_WorkshopProblems2010.pdf#page=28)

## The coefficient

Choose an integer $q\ge3$. Join two end pieces by a path between their roots, of length at least one edge and with new internal vertices. Each end piece consists of a root, one path starting there, and any number of extra rooted trees joined to the root by one edge each. Each extra tree has fewer than $q$ vertices. These small trees can have arbitrary shapes.

Let $\ell_L,\ell_R$ be the lengths in edges of the two end paths. Put $A=1+\lfloor\ell_L/q\rfloor$, $B=1+\lfloor\ell_R/q\rfloor$, $k=A+B-1$, and assume $A,B\ge2$. Let $u,v$ be the orders of the two complete end pieces, including their roots. Suppose

$$
qA<u\le q(A+1),\qquad qB<v\le q(B+1),\qquad n=|T|\ge 2qk+2.
$$

Then

$$
[e_{n-qk}e_q^k]X_T=(q-1)^{k-2}\big((1-qk)n+q^2(k^2-1)\big)<0.
$$

In particular, the sizes and shapes of the individual extra trees affect this coefficient only through the displayed conditions and $n$.

## Extracting one large part

For any tree $T$ of order $n$, and $b=n-qk>0$ distinct from $q$, let $\theta_q$ send $e_q$ to one and all other positive-degree elementary functions to zero. For $0\le i\le k$, write

$$
W_i=\sum_{S}\theta_q(X_{T-S}),
$$

where $S$ ranges over connected vertex sets with $|T-S|=qi$. Then

$$
[e_b e_q^k]X_T = \sum_{i=0}^k (-1)^{k-i}(n-qi)W_i. \tag{1}
$$

Indeed, specialize $e_b=t,e_q=1$ and every other generator to zero and take the coefficient of $t$. Homogeneity isolates the claimed coefficient even when $q$ divides $b$. In Stanley's expansion $X_T=\sum_{H\subseteq E(T)}(-1)^{|H|}\prod_C p_{|C|}$, exactly one component $S$ supplies the derivative. It contains all of its $|S|-1$ internal edges. By $\sum_{s\ge1}p_s z^s/s=-\log(\sum_{j\ge0}(-1)^je_jz^j)$, the derivative of $p_s$ vanishes unless $s=b+qj$, when it equals $s(-1)^{b+1+(q+1)j}$. Including the internal edge sign gives $s(-1)^j$. Summing over the remaining edges gives precisely $\theta_q(X_{T-S})$. This proves (1). [Stanley’s chromatic symmetric function and edge-subset expansion](https://math.mit.edu/~rstan/pubs/pubfiles/100.pdf)

## Evaluating the two ends

Write $r=q-1$ and $P_j=\theta_q(X_{P_{qj}})$ with the empty path allowed. Stanley's path generating function specializes, after using $x$ to mark blocks of $q$ vertices, to

$$
P(x)=\sum_{j\ge0}P_jx^j={1+x\over 1-rx}.
$$

Thus $P_0=1$ and $P_j=qr^{j-1}$ for $j\ge1$. Path orders not divisible by $q$ give zero by homogeneity. A component of size $jq$ containing only kept edges in Stanley's sum contributes $q(-1)^{j-1}$, including all its edge signs. This follows from the same logarithm identity.

There is an edge on the connecting path with at least $qk+1$ vertices on each side. Indeed $u,v\le qk$ since $A,B\ge2$, and successively moving the cut along the path changes the side size by one. Every connected $S$ in (1) contains both ends of this chosen edge, because at most $qk$ vertices lie outside $S$. Thus the omitted forests may be chosen independently in the two end pieces up to their respective endpoints of the cut. This describes the coefficients through degree $k$ of $W(x)=\sum_i W_ix^i$.

On the left put $a=A-1$ and $U=\lceil u/q\rceil=A+1$. If the hub belongs to $S$, all its small twigs stay: any omitted component within a twig would have positive size less than $q$ and zero evaluation. Only a terminal segment of the long end path can be omitted. Its contribution at degree $j$ is $P_j$ for $0\le j\le a$.

If the hub is omitted together with $qj$ vertices on this side, the omitted component consists of the whole left end piece and an additional $qj-u$ vertices along the connector. Its evaluation is needed for $U\le j\le k$. In its edge-subset expansion all twig edges must be kept. At its hub, the far end of the long pendant path can detach a path of $qh$ vertices, with $0\le h\le a$. Likewise the new connector arm can detach a path of $qg$ vertices with $0\le g\le j-U$. Here “detach a path” allows all possible edge subsets on that detached segment, giving the factor $P_h$ or $P_g$; the cut nearest the hub is fixed by the segment length. The connected hub block retains $q(j-h-g)>0$ vertices. Thus the evaluation equals

$$
q(-1)^{j-1}
 \left(\sum_{h=0}^a(-1)^hP_h\right)
 \left(\sum_{g=0}^{j-U}(-1)^gP_g\right)
=-qr^{a+j-U}.
$$

The sign uses $U=a+2$. The alternating sums telescope to $(-r)^a$ and $(-r)^{j-U}$. The available connector segment on the left is long enough for every $j\le k$ because the entire side has at least $qk+1$ vertices. Hence, through degree $k$, the left omission series is

$$
\sum_{j=0}^a P_jx^j-\frac{qr^a x^{a+2}}{1-rx}
=P(x)(1-qr^{A-1}x^A).
$$

The right side gives the same formula with $B$. Their product is $W$ through degree $k$.

## Simplifying the answer

Put $F(x)=W(x)/(1+x)$, and $H(x)=F(x)/(1+x)$. From (1), the coefficient in question is

$$
(n-qk)[x^k]F-q[x^{k-1}]H.
$$

The term shifted by $A+B$ contributes to neither requested coefficient. Expanding $(1-rx)^{-2}$ gives

$$
[x^k]F=r^{k-2}(1-qk),\qquad [x^{k-1}]H=r^{k-2}(q-k).
$$

For example, the first expression divided by $r^{k-2}$ is
$r^2(k+1)+rk-q((k-A+1)r+k-A+(k-B+1)r+k-B)$.
This proves the formula. Its factor in parentheses is also
$1-q^2-(qk-1)(n-qk-1)$, strictly negative under the hypotheses.

## The example in the workshop proceedings

Give the left hub pendant arm lengths $25,2,1$, the right hub lengths $37,1,1$, and join them by a path of $L$ edges. Then $u=29$, $v=40$, and $n=L+68$. For $q=13$, the parameters are $A=2$, $B=3$, $k=4$. Hence for every $L\ge38$,

$$
[e_{L+16}e_{13}^4]X_T=365040-7344(L+68).
$$

In Figure 1, $L=73$ and the coefficient is $-670464$. The two hubs, one with a two-edge pendant branch and another with two pendant leaves, are both of degree four.

The same coefficient is negative for each $1\le L\le37$ by exact finite computation. Among these 37 values the largest is $-59748$, at $L=10$. Thus all positive connecting lengths in this family are covered. The affine formula is asserted only on its stated range. The published connected-partition property is used only for the original example.

[Independent verifier](marczyk.py) evaluates Stanley's expansion by retaining the order of the component containing the current root. On attaching a child one either cuts the edge, multiplying by the child's closed value, or keeps it, joining component sizes and reversing the sign. The power sums are computed by Newton's identities. The script reconstructs the coefficient of $e_b$ by exact interpolation; it checks every short length, compares the affine answer for every $38\le L\le160$ and tests the general formula on 108 additional trees with varied twigs.

[Lean certificate](Marczyk.lean) verifies the general scalar coefficient simplification and sign. At $q=13$ it also computes the three short spider evaluations, the five convolution weights $(1,26,325,1872,-5772)$, and the value $-670464$. The identification of those weights with the actual chromatic symmetric function, the general generating-series argument and the size threshold for a separating edge are the written proof above.

### A direct Lean check of all short distances and the published example

[PathCertificate.lean](PathCertificate.lean) gives an independent kernel calculation at $L=1,\dots,37$ and $L=73$. For $q=13$ and $b=L+16$, work modulo $t^2$ with $e_{13}=1$, $e_b=t$ and all remaining elementary generators zero. A single kept component contributes $H(m)=(-1)^{m-1}p_m$. Its constant term is $13(-1)^{j-1}$ if $m=13j>0$, while its linear term is $m(-1)^j$ if $m=b+13j$. The constant path values were computed above. For a path of $m=b+13j$ vertices the linear term is

$$
[y^j]\frac{b+(b-13)y}{(1-12y)^2},
$$

by differentiating the path generating series. Other unsupported orders give zero in the corresponding term.

Cut the long pendant arms immediately beyond their hub blocks: their detached tails have orders $x,y$ and contribute the two path values. The three arms of lengths one or two cannot detach any nonempty path of nonzero weight. The hub pieces now have sizes $u'=29-x$, $v'=40-y$. If every connector edge is kept, the contribution is $H(u'+v'+L-1)$. Otherwise the first and last cut leave $m$ internal vertices in the middle, which contribute a path value of that order; $m=0$ signifies a single cut. For $s=0,\dots,L-1-m$, the two outer component factors are

$$
H(u'+s) H(v'+L-1-m-s).
$$

These cases partition all edge subsets and the code skips only orders giving zero. Taking the linear term proves the certificate computes the desired coefficient. Both finite declarations pass Lean's kernel with **no axioms**. The graph-to-sum identification is this written argument.

The proof uses Stanley's identities and the already published tree. The maximum-degree result for caterpillars covers a different class. Full priority for the coefficient formula has not been established. [Tang–Wang–Wang on caterpillars](https://arxiv.org/abs/2610.39481) · [Li on coefficients and connected partitions](https://arxiv.org/abs/2503.09484)
