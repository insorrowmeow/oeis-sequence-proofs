# Simple negative zeros of the rows of the squared Delannoy triangle

**Theorem.** For every integer $n\ge1$, the generating polynomial of row $n$ of the ordinary matrix product $D^2$ has $n$ distinct strictly negative zeros. Here $D(n,k)$ counts paths from $(0,0)$ to $(n-k,k)$ with steps east, north, and northeast. Row zero is the constant one.

This proves the Delannoy assertion of Mao and Wang's Conjecture 4.1. They also ask about the Eulerian triangle. In October 2026 the trureturing project reported a candidate proof of strict negativity in all degrees. It described the division into a complex arc and a complementary real interval and formalized the divided-difference identity and the root count from the arc. The present self-contained proof compares the amplitudes on the real interval and joins the two ordered lists of alternating signs, giving simplicity of every zero as well. [Mao and Wang, §4](https://arxiv.org/pdf/2607.01572) · [Earlier proof candidate](https://github.com/the-omega-institute/trureturing/issues/15051) · [Earlier partial formalization](https://github.com/the-omega-institute/trureturing/pull/15117)

## The row polynomials and a divided difference

Write $F_n(x)=\sum_{k=0}^n D(n,k)x^k$ and $G_n(x)=\sum_{j=0}^n D(n,j)F_j(x)$. A last-step decomposition gives $F_0=1$, $F_1=1+x$, and

$$F_{n+2}(x)=(1+x)F_{n+1}(x)+xF_n(x).$$

If $u,v$ are the distinct roots of $w^2-(1+x)w-x$, the recurrence gives $F_j(x)=(u^{j+1}-v^{j+1})/(u-v)$. Summing with the weights $D(n,j)$ therefore yields

$$G_n(x)=\frac{h_n(u)-h_n(v)}{u-v},\qquad h_n(w)=wF_n(w). \tag{1}$$

Set $q=\sqrt2-1$ and $p=\sqrt2+1$. For $q^2<t<p^2$, define $\theta(t)\in(0,\pi)$ by

$$\cos\theta(t)=\frac{1-t}{2\sqrt t}.$$

The function $\theta$ increases continuously from $0$ to $\pi$ because $\tfrac12(t^{-1/2}-t^{1/2})$ strictly decreases, with endpoint values $1$ and $-1$. At $x=-t$, the characteristic roots are $\sqrt t\,e^{\pm i\theta(t)}$. The same recurrence gives

$$F_n(-t)=(\sqrt t)^n\frac{\sin((n+1)\theta(t))}{\sin\theta(t)}. \tag{2}$$

This identifies all $n$ roots of $F_n$ as the negatives of the increasing sequence $t_1,\ldots,t_n$ given by $\theta(t_j)=j\pi/(n+1)$. Indeed $F_n$ is monic of degree $n$. None of the $t_j$ equals $p$, because a polynomial with integer coefficients vanishing at $-1-\sqrt2$ would also vanish at its conjugate $-1+\sqrt2=q$, while $F_n(q)>0$. Write $m=\#\{j:t_j<p\}$.

## A sequence of alternating signs

In the complex plane set $u=-1+\sqrt2\,e^{i\phi}$ and $v=\overline u$, where $0<\phi<\pi$. Then $|u|^2=1-2\Re u$. Taking $x=-|u|^2$ gives $u+v=1+x$, $uv=-x$, so (1) says that $G_n(x)=\Im h_n(u)/\Im u$. As $\phi$ increases, $x$ strictly decreases from $-q^2$ to $-p^2$.

Since $h_n(w)=w\prod_{j=1}^n(w+t_j)$, take its phase to be the sum of the individual arguments of these $n+1$ factors, each in $(0,\pi)$ on the open arc. The sum extends continuously with initial value zero. At the other endpoint its value is $(m+1)\pi$, because $u$ and precisely $m$ of the factors $u+t_j$ approach strictly negative numbers from above. Thus there are $m+1$ successively ordered points attaining the phases $(j+\frac12)\pi$ for $j=0,\ldots,m$. One can take the first hitting time of each successive level. The values of $G_n$ at the corresponding decreasing negative arguments have signs $(-1)^j$.

For each $j=m+1,\ldots,n$, choose the unique $t$ with $\theta(t)=(j+\frac12)\pi/(n+1)$. Then $t_j<t<p^2$ and $t>p$. Set

$$s=1+\frac{2}{t-1},\qquad x=-st.$$

Here $1<s<p<t$. Also $s+t=st-1$, so $u=-s,v=-t$ are the two characteristic roots for $x$ in (1). The function $st=t+2+2/(t-1)$ has derivative $1-2/(t-1)^2>0$ for $t>p$. Its value at $p$ is $p^2$. These new arguments $x$ therefore decrease strictly, all below the complex-arc samples.

The angles satisfy $\pi/2<\theta(s)<\theta(t)<\pi$. In particular $0<\sin\theta(t)<\sin\theta(s)$. At the sample $\sin((n+1)\theta(t))=(-1)^j$, so (2) gives

$$|tF_n(-t)|=\frac{t(\sqrt t)^n}{\sin\theta(t)}
>\frac{s(\sqrt s)^n}{\sin\theta(s)}
\ge |sF_n(-s)|.$$

By (1), the sign of $G_n(-st)$ is the sign of $tF_n(-t)-sF_n(-s)$, hence $(-1)^j$.

There are now $n+1$ strictly decreasing negative sample points, indexed by $j=0,\ldots,n$, whose signs alternate. These give a root in each of the $n$ open intervening intervals. Since $D(n,n)=1$, the degree of $G_n$ is exactly $n$. The intervals thus contain every root, each with multiplicity one.
