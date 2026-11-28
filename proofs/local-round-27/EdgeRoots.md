# Uniform simple negative zeros near the origin

Fix integers \(k\ge1\) and \(0\le i\le k\). We use the Ma–Wang convention for the descent polynomial \(A_{k,i}\), with a nonzero constant term. The numerator in the original Gessel–Lin–Zeng convention is \(tA_{k,i}(t)\). Put \(d=2k-i\) and \(J=\lfloor\sqrt{k/8}\rfloor\).

**Theorem.** For every integer \(1\le j\le J\), exactly \(j-1\) zeros of \(A_{k,i}\), counted with multiplicity over \(\mathbb C\), lie in \(|t|<\exp(-d/j)\). There are no zeros on that circle. Consequently for \(1\le j<J\) the interval

\[
\big(-\exp(-d/(j+1)),\,-\exp(-d/j)\big)
\]

contains exactly one zero. Each of these zeros is simple. This gives at least \(\max(0,J-1)\) distinct simple negative zeros, simultaneously for every deletion count, including the open interior diagonals. The proof below does not resolve the other zeros.

## A bound on the diagonal coefficients

Let \(b_n=[z^i]h_k(1(1+z),\ldots,n(n+z))\), where \(h_k\) is the complete homogeneous symmetric polynomial, and set \(b_0=0\). The complete homogeneous expression follows from the second-kind Jacobi–Stirling recurrence by removing one occurrence of the largest part, or directly by expanding the product of geometric series. The diagonal generating identity gives, for \(|t|<1\),

\[
F(t)=\sum_{n\ge1} b_n t^n=\frac{t A_{k,i}(t)}{(1-t)^{3k-i+1}}.
\]

[Gessel, Lin and Zeng, diagonal generating functions](https://arxiv.org/abs/1201.0622) · [Ma and Wang, internal descents convention](https://arxiv.org/html/2610.03111v1)

Write \(p=i/k\), \(C_n=b_n/(\binom{k}{i} n^d)\), and

\[
B_n=\prod_{a=1}^{n-1}\big[(1-a/n)(1+(1-p)a/n)\big]^{-1}.
\]

We claim that for every \(n\ge1\),

\[
(1-n^2/k)B_n\le C_n\le B_n,\qquad B_n\le B_{n+1}\le eB_n.\tag{1}
\]

In each monomial of \(h_k\), label the \(k\) factors in their weakly increasing order and choose \(i\) positions uniformly without replacement to supply \(z\). A factor with normalized index \(q=a/n\) contributes \(q\) if its position was chosen and \(q^2\) otherwise. The normalization accounts for the \(\binom{k}{i}\) possible choices and the common factor \(n^d\). Factors with \(a=n\) contribute one. Introduce the generating series for the factors with \(a<n\),

\[
Z(u,v)=\prod_{a=1}^{n-1}\frac{1}{1-u(q^2+q(1-q)v)}=\sum_{\ell,s\ge0}c_{\ell s}u^\ell v^s,\qquad q=a/n.
\]

All the coefficients are nonnegative. An exponent \(s\) designates \(s\) prescribed positions among the \(\ell\) factors with index below \(n\). Their joint probability of being chosen is \((i)_s/(k)_s\), where \((h)_s\) denotes a falling factorial. Filling the remaining \(k-\ell\) positions with the index \(n\) gives

\[
C_n=\sum_{\ell\le k}\sum_{s=0}^{\ell}c_{\ell s}\frac{(i)_s}{(k)_s}.
\]

Replacing this probability by \(p^s\) and allowing all \(\ell\) gives the upper bound \(Z(1,p)=B_n\). For the lower bound, put probability mass \(c_{\ell s}p^s/B_n\) on \((L,S)=(\ell,s)\), with the usual convention \(0^0=1\). For \(i>0\) and \(s\le k\),

\[
1-\frac{(i)_s}{(k)_s p^s}\le 1-\frac{(i)_s}{i^s}\le \frac{s(s-1)}{2i}.
\]

The last inequality is the union bound for a collision in \(s\) independent draws from \(i\) labels. Thus the relative loss in the upper bound is at most \(\Pr(L>k)+\mathbb E[S(S-1)]/(2i)\). At \(i=0\) only the first loss occurs.

Logarithmic differentiation of the finite product in \(u\), at \((1,p)\), gives

\[
\mathbb E L=\sum_{a<n}\frac{q^2+q(1-q)p}{1-q^2-q(1-q)p}\le\sum_{a<n}\frac{a}{n-a}\le n(n-1)/2.
\]

For the other moment, the probability generating function \(Z(1,pv)/B_n\) is the product of \((1-h_a(v-1))^{-1}\) with \(h_a=pq/(1+(1-p)q)\). Hence

\[
\mathbb E[S(S-1)]=(\sum h_a)^2+\sum h_a^2\le 2\big(p(n-1)/2\big)^2.
\]

Markov's inequality for \(L\) and \(i=pk\) now give total relative loss at most \(n^2/k\). For monotonicity of \(B_n\), pair each old factor with the new index \(a+1\). The quantity \(q^2+pq(1-q)\) increases with \(q\), and \((a+1)/(n+1)\ge a/n\). For the upper ratio, factor \(B_n\) as \(n^{n-1}/(n-1)!\) divided by \(\prod_{a<n}(1+(1-p)a/n)\). The denominator increases by the same pairing. The ratio of the numerators is \((1+1/n)^n\le e\). This proves (1), including the empty-product case \(n=1\).

## Counting all the zeros in each disk

Take \(8j^2\le k\), and put \(r=\exp(-d/j)\) and \(w_n=n^dr^n\). At the central index the modulus of the summand, after division by \(\binom{k}{i}B_jw_j\), is at least \(1-j^2/k\ge 7/8\).

For \(n\ge j\) the consecutive ratio \(w_{n+1}/w_n\) decreases with \(n\). At \(j\) it is at most \(\exp(-d/(4j^2))\), since

\[
x-\log(1+x)=\int_0^x\frac{u}{1+u}\,du\ge\frac{x^2}{2(1+x)}\qquad(x\ge0).
\]

In the reverse direction \(w_{n-1}/w_n\) is largest at \(n=j\) among \(2\le n\le j\), and there it is at most \(\exp(-d/(2j^2))\), by \(\log(1-x)+x\le-x^2/2\) for \(0\le x<1\). There is no left tail for \(j=1\). By (1), successive upper weights \(B_n w_n\) cost at most a factor \(e^{-1}\) per step to the right and \(e^{-4}\) per step to the left, since \(d\ge k\ge8j^2\). The sum of the moduli of every other summand, in the same units, is at most

\[
\frac1{e-1}+\frac1{e^4-1}<\frac23+\frac1{15}<\frac78.
\]

On the entire circle \(|t|=r\), the term \(b_jt^j\) therefore strictly dominates the rest of \(F(t)\). Rouché's theorem gives exactly \(j\) zeros of \(F\) in the disk, counted with multiplicity. The factor \(t\) accounts for one simple zero at the origin since \(b_1=\binom{k}{i}\). The denominator has no zero in the disk. Between two successive circles there is exactly one zero counted with multiplicity. Its complex conjugate would lie in the same annulus, so the zero is real and simple. Positive coefficients exclude the positive half axis. This proves the theorem.

## A bound that survives arbitrary nonnegative weights

The counterexamples in the [weighted note](weighted/Obstruction.md) show that arbitrary weights can produce nonreal zeros. Nevertheless a growing initial segment of zeros is real for **every** choice of weights. Let \(Q=\sum_{|S|=i}w_S A_{k,S}\), with \(w_S\ge0\) and \(\sum w_S>0\). For each integer \(j\ge1\) with \(16j^3\le d=2k-i\), the disk \(|t|<e^{-d/j}\) contains exactly \(j-1\) zeros of \(Q\) counted with multiplicity, and its boundary contains none. As above, every annulus between consecutive such radii contains a simple negative zero.

To check this, fix a deletion set \(S\) and put \(e_h=1\) if \(h\in S\), \(e_h=2\) otherwise. The coefficient of \(t^n\) in \(tA_{k,S}(t)/(1-t)^{3k-i+1}\) is

\[
b_S(n)=\sum_{1\le a_1\le\cdots\le a_k\le n}\prod_{h=1}^k a_h^{e_h}.
\]

Indeed let \(\theta=t\,d/dt\). If the current word length is \(L\) and its polynomial is \(P\), applying \(\theta\) to \(tP/(1-t)^{L+1}\) produces \(tD_LP/(1-t)^{L+2}\) by direct differentiation. Inserting a singleton therefore applies \(\theta\). Inserting an equal pair applies \(\theta\) and then divides by \(1-t\) because the new length is \(L+2\). Start from \(t/(1-t)\) for the empty word. At level \(h\) this gives the partial sum \(\sum_{a\le n} a^{e_h}b_{\mathrm{previous}}(a)\), proving the displayed formula.

The all-\(n\) term gives \(b_S(n)\ge n^d\). After division by \(n^d\), each occurrence of \(a<n\) costs at least one power of \(a/n\). Summing a geometric series over its possible multiplicities gives

\[
1\le b_S(n)/n^d\le \prod_{a<n}(1-a/n)^{-1}=n^{n-1}/(n-1)!\le e^{n-1}.
\]

The last inequality follows by the successive ratio \((1+1/n)^n\le e\). The same bounds hold for the weighted average \(\sum_S w_S b_S(n)/\sum_S w_S\). Use again \(w_n=n^d e^{-dn/j}\) for the radial factor. Relative to \(w_j\), the center term of the averaged series has modulus at least one. At distance \(h\ge1\) on either side, the upper bound is at most \(e^{j+h-1}\exp(-dh/(4j^2))\) by the consecutive ratios proved above. At \(d\ge16j^3\), both tails together are bounded by

\[
\frac{2e^{j-1}}{e^{4j-1}-1}<1
\]

for every \(j\ge1\). The same Rouché argument now gives the claimed zero count and simplicity for \(Q\).
