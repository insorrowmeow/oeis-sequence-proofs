# The sharp smallest-class bound for three parallel classes

Let $M(c,a,b)$ be the rank-two matroid whose three parallel classes have sizes $1\le c\le a\le b$. Write $H(c,a,b;t)$ for the Ehrhart numerator of its independence polytope.

**Theorem.** If $c\le2$, all zeros of $H(c,a,b;t)$ are simple and negative. The counterexample with $c=3$ shows that two is the largest uniform bound on the smallest class. No claim here classifies the individual matroids with $c\ge3$.

We use the Jacobi identities and the quadrature estimate in Houshan Fu's Lemma 3.2. Fu proves a smallest-class bound of three for **base** polytopes. The perturbation and integral below are for independence polytopes. [Fu, §§2–3](https://arxiv.org/html/2609.37439v2#S3)

## The two binomial polynomials

Set $N=1+c+a+b$ and $J_{p,q}(t)=\sum_{j\ge0}\binom pj\binom qj t^j$. Introduce one slack coordinate. The points in the dilated independence polytope become the nonnegative $(n+1)$-tuples of sum $2s$ in which each of the three original classes has sum at most $s$. Imposing the further bound that the slack be at most $s$ gives the base polytope of the matroid with classes $(1,c,a,b)$. For slack greater than $s$, every other class bound is automatic. There are $\binom{s-1+n}n$ such points, with numerator $t$ in dimension $n$. Thus $H=h^*_{\rm base}(1,c,a,b)+t$.

In Fu's coefficient formula (2.1), writing $p_{r,N}$ for its correction, $p_{1,N}=t$. It follows that $H-h^*_{\rm base}(c+1,a,b)=p_{c+1,N}-p_{c,N}$. By Fu's (2.5) the coefficient of $t^j$ in this difference is $\binom{c+1}j\binom{N-c-2}{j-1}$ for $1\le j\le c+1$. Substituting in Fu's identities (3.2) and (3.3) gives

$$
\begin{aligned}
H(1,a,b;t)&=J_{a+1,b+1}(t)-t,\\
H(2,a,b;t)&=J_{a+2,b+2}(t)-tJ_{a+1,b+1}(t)-3t-(a+b)t^2.
\end{aligned}
$$

The first expression is exactly the *base* numerator of the rank-two matroid with parallel classes $(1,a+1,b+1)$, by Fu's (3.1). Its roots are simple and negative by the proof of Fu's Theorem 1.1(1), including $a=b=1$. This proves the first case.

## Two elements in the smallest class

Put $k=a+2\ge4$, $\delta=b-a$, and $v=2k+\delta\ge8$. Write $\varphi(u)=P_k^{(0,\delta)}(1-2u)$ for the Jacobi polynomial normalized to $\varphi(0)=1$. Let $0<u_1<\dots<u_{k-1}<1$ be the critical points. By strict interlacing, $\varphi(u_i)$ has sign $(-1)^i$. With $t=-u/(1-u)$, the binomial identity for $J$ yields

$$
 (1-u)^k H(2,a,b;t)=\varphi(u)+uP_{k-1}^{(0,\delta)}(1-2u)+g(u),
\qquad g(u)=u(1-u)^{k-2}(3-(v-1)u).
$$

At each $u_i$, by the adjacent-degree Jacobi identity following Fu's equation (3.15), the first two terms equal $L(u_i)\varphi(u_i)$ with

$$
L(u)=1+u-\frac{v}{k+\delta}u^2
     =(1-u)(1+2u)+\frac{\delta}{k+\delta}u^2.
$$

In particular $L(u)\ge(1-u)(1+2u)>0$ on $(0,1)$. The polynomial $g/(1-u)$ has degree at most $k$ and vanishes at both endpoints, since $k\ge4$. Fu's inequality (3.9) applied to it gives

$$
\frac{|g(u_i)|^2}{(1-u_i)^2(1+2u_i)^2|\varphi(u_i)|^2}
\le \frac{k(k+\delta+1)u_i(1-u_i)}{(1+2u_i)^2}\,I(v)
\le \frac{v(v+2)}{48} I(v).
$$

The last inequality uses $(1+2u)^2-12u(1-u)=(1-4u)^2$ and $4k(k+\delta+1)=v(v+2)-\delta(\delta+2)$. The integral in this estimate is

$$
I(v)=\int_0^1 u(1-u)^{v-7}(3-(v-1)u)^2\,du
=\frac{3(v^2-9v+26)}{(v-6)(v-5)(v-4)(v-3)}.
$$

Indeed, integrating the three terms using $\int_0^1 u^j(1-u)^m\,du=j!/\prod_{l=1}^{j+1}(m+l)$ gives the displayed expression. To see that the bound is strictly less than one, set $w=v-8\ge0$. Then

$$
\begin{aligned}
&16(v-6)(v-5)(v-4)(v-3)-v(v+2)(v^2-9v+26)\\
&\hspace{12mm}=15w^4+199w^3+912w^2+1580w+480>0.
\end{aligned}
$$

Consequently the transformed numerator has sign $(-1)^i$ at $u_i$ and is positive at zero. If $\delta>0$, the coefficient of $t^k$ in $H$ is $\binom{k+\delta-1}{k}>0$, so the value at $u=1$ has sign $(-1)^k$. Alternation supplies $k$ distinct zeros in $(0,1)$ and hence $k$ simple negative zeros of $H$. If $\delta=0$, the top coefficient vanishes and the coefficient at $t^{k-1}$ is $k^2-(k-1)^2=2k-1>0$. Alternation from zero through $u_{k-1}$ supplies $k-1$ distinct roots, again exhausting the degree. This also covers $a=b=2$.

## Four classes with two singleton classes

The same argument proves that all independence numerators for classes $(1,1,a,b)$, $1\le a\le b$, have simple negative roots. In the three-class formula for $(2,a,b)$ replace the correction $p_{2,N}=3t+(a+b)t^2$ by two corrections $p_{1,N}=t$. This leaves $J_{a+2,b+2}-tJ_{a+1,b+1}-2t$. The polynomial identity still holds for $a=1$ since the coefficient formula is independent of the ordering of the classes. Here $k=a+2\ge3$ and $g(u)=2u(1-u)^{k-1}$. After dividing by $1-u$, Fu's quadrature estimate gives the same bound with $I(v)=4/((v-4)(v-3))$. Since $v\ge6$, one has $12(v-4)(v-3)-v(v+2)=11(v-6)^2+46(v-6)+24>0$. The same endpoint argument works, including $a=b=1$.
