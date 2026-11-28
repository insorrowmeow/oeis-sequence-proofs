# Products of two weighted Delannoy triangles

Give a northeast step weight \(a\) and give east and north steps weight one. Let \(D_a(n,k)\) be the resulting weighted path count to \((n-k,k)\). For example \(D_1\) is the triangle in Mao and Wang's question. The following extension permits the two matrices in the product to differ.

**Theorem.** For every \(a>0\), \(b\ge 1/3\), and integer \(n\ge 1\), the row polynomial \(G_n(x)\) of the ordinary matrix product \(D_aD_b\) has exactly \(n\) simple strictly negative zeros. The zeroth row is one. The lower bound on \(b\) is sufficient. [Original unweighted problem, §4](https://arxiv.org/pdf/2607.01572)

Write \(F_{a,n}(w)=\sum_k D_a(n,k)w^k\). Splitting paths by the last step gives \(F_{a,0}=1\), \(F_{a,1}=1+w\), and

$$
F_{a,n+2}=(1+w)F_{a,n+1}+aw F_{a,n}.
$$

For distinct roots \(u,v\) of \(z^2-(1+x)z-bx\), solve this recurrence with parameter \(b\) and take the linear combination with coefficients \(D_a(n,k)\). With \(h(w)=wF_{a,n}(w)\) one obtains

$$
G_n(x)=\frac{h(u)-h(v)}{u-v}.
$$

Put \(L=(\sqrt{1+a}-\sqrt a)^2\) and \(U=(\sqrt{1+a}+\sqrt a)^2\). For \(L<t<U\) let \(\theta_t=\arccos((1-t)/(2\sqrt{at}))\). The angle increases strictly and continuously from \(0\) to \(\pi\). The same recurrence gives

$$
F_{a,n}(-t)=(\sqrt{at})^n\frac{\sin((n+1)\theta_t)}{\sin\theta_t}.
$$

Thus \(F_{a,n}\) is monic with roots \(-t_1,\ldots,-t_n\), where \(\theta_{t_j}=j\pi/(n+1)\) and \(t_1<\cdots<t_n\).

Set \(R=\sqrt{b(b+1)}\), \(p=b+R\), \(q=R-b\) and \(m=\#\{j:t_j<p\}\). Take \(u=-b+Re^{i\phi}\), \(v=\overline u\), \(0<\phi<\pi\), and \(x=-|u|^2/b\). The circle equation gives \(2\Re u=1-|u|^2/b\), so \(u,v\) are the required quadratic roots. As \(\phi\) increases, \(x\) strictly decreases from \(-q^2/b\) to \(-p^2/b\), and \(G_n(x)=\Im h(u)/\Im u\).

On this arc \(h(u)=u\prod_j(u+t_j)\). Take its continuous phase to be the sum of the arguments of the individual factors in the upper half-plane. It starts at zero and tends to \((m+1)\pi\), with an extra \(\pi/2\) if \(t_j=p\) for some \(j\). Indeed, the argument of the exceptional factor \(u+p=R(1+e^{i\phi})\) is \(\phi/2\). All other limits follow directly from the signs of the real endpoints. The intermediate value theorem gives successive points reaching the levels \((j+1/2)\pi\), for \(0\le j\le m\). For instance, take the first hitting time of each such level. At the corresponding strictly decreasing negative \(x\)'s, the signs of \(G_n(x)\) are \((-1)^j\).

For each remaining \(j=m+1,\ldots,n\), take the unique \(t\) for which \(\theta_t=(j+1/2)\pi/(n+1)\). Then \(t>t_j\ge p\). Define

$$
s=b+\frac{b(b+1)}{t-b},\qquad x=-st/b.
$$

Since \((s-b)(t-b)=b(b+1)\), the quadratic roots are \(-s,-t\), with \(b<s<p<t\). The derivative of \(st\) with respect to \(t\) is \(b[1-b(b+1)/(t-b)^2]>0\), and \(st=p^2\) at \(t=p\). The new values of \(x\) thus continue in strictly decreasing order below the arc. Since \(b\ge1/3\), \(p\ge1\), so \(st>1\). In particular,

$$
\frac{(1-t)^2}{t}-\frac{(1-s)^2}{s}
=(t-s)\left(1-\frac1{st}\right)>0.
$$

The cosine defining \(\theta_s\) therefore has smaller absolute value than the one defining \(\theta_t\). Hence \(s\) lies in \((L,U)\) and \(\sin\theta_s>\sin\theta_t>0\). At the specified sample,

$$
|tF_{a,n}(-t)|=
\frac{t(\sqrt{at})^n}{\sin\theta_t}>
\frac{s(\sqrt{as})^n}{\sin\theta_s}\ge |sF_{a,n}(-s)|.
$$

The divided difference gives \(G_n(-st/b)=[tF_{a,n}(-t)-sF_{a,n}(-s)]/(t-s)\), whose sign is \((-1)^j\). This gives \(n+1\) alternating signs at strictly decreasing negative sample points, also when \(m=0\) or \(m=n\). There is a distinct zero in every intervening interval. The row polynomial is monic of degree \(n\), so all zeros are accounted for and are simple.

The unweighted complex-arc construction and a written proof candidate appeared in the October 2026 trureturing discussion. The extension above uses the two different step weights and treats possible ordinary zeros at the endpoint \(p\). [Earlier discussion, issue 15051](https://github.com/the-omega-institute/trureturing/issues/15051)
