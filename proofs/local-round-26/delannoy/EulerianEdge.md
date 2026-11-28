# Real zeros at the large-root edge of the squared Eulerian triangle

Let \(A(n,k)\) count permutations of \(n\) with \(k-1\) descents, and write \(P_n(x)=\sum_{k=1}^n(A^2)(n,k)x^k\). Mao and Wang ask whether every root is nonpositive and real. The result below gives a growing lower bound for the number of distinct negative roots. [Mao and Wang, concluding problem](https://arxiv.org/pdf/2607.01572)

**Theorem.** For all sufficiently large \(n\), \(P_n\) has at least \(2\lfloor(n/(100\log n))^{1/3}\rfloor\) distinct negative roots. For each fixed \(k\ge0\), two of its roots occur at the scale \(((k+2)/(k+1))^n\). Their limiting constants are given by the roots of the quadratic below.

## Leading coefficients

Put \(e(m,h)=A(m,h+1)\), \(b_{n,j}=[x^{n-j}]P_n(x)\) and \(R_n(z)=z^nP_n(1/z)\). Eulerian symmetry gives, for \(0\le j<n\),

\[
b_{n,j}=\sum_{s=0}^{j}e(n,s)e(n-s,j-s).
\]

We have \(e(m,h)\le(h+1)^m\). Indeed, assign each entry of a permutation to the index of its increasing run. Sorting the elements of each run and concatenating recovers the permutation. By inclusion-exclusion in the Eulerian formula,

\[
\left|\frac{e(m,h)}{(h+1)^m}-1\right|
 \le \exp\!\left((m+1)e^{-m/(h+1)}\right)-1.
\]

In detail, the terms indexed by \(i\ge1\) in \(\sum_i(-1)^i\binom{m+1}i(h+1-i)^m\), through \(i=h\), have relative size at most \((m+1)^i e^{-mi/(h+1)}/i!\).

Write \(M_j=\lfloor(j+2)^2/4\rfloor=\max_{0\le s\le j}(s+1)(j-s+1)\). Then \(b_{n,j}\le(j+1)M_j^n\). At \(j=2k\) the unique maximum in this product occurs at \(s=k\). At \(j=2k+1\) both \(s=k\) and \(s=k+1\) give the maximum. The factor with exponent \(n-s\) rather than \(n\) contributes \((j-s+1)^{-s}\). Consequently the three limiting coefficients \(b_{n,j}/M_j^n\), for fixed \(j=2k,2k+1,2k+2\), are

\[
a=(k+1)^{-k},\qquad b=(k+2)^{-k}+(k+1)^{-k-1},\qquad c=(k+2)^{-k-1}.
\]

The quadratic \(a-by+cy^2\) has two distinct positive roots. Indeed, the product of the two summands in \(b\) is \(ac(k+2)/(k+1)>ac\). Thus \(b^2>4ac\).

## Local limiting shape

Let \(r=(k+1)/(k+2)\) and \(M=M_{2k}r^{2k}\). The three values \(M_jr^j\) for \(j=2k,2k+1,2k+2\) equal \(M\). All other values are smaller. More precisely, if \(d\) is the integer distance of \(j\) from this set, then

\[
M_jr^j/M\le \exp[-d/(k+2)^2].
\]

Indeed \(M_{j+1}/M_j=(h+2)/(h+1)\) for \(j=2h,2h+1\). To the right the first successive ratio after multiplying by \(r\) is \(1-1/(k+2)^2\), and the later ones are smaller. To the left the first inverse ratio is \(1-1/(k+1)^2\), when the left part exists.

It follows that \(R_n(-yr^n)/(M^n y^{2k})\) converges to \(a-by+cy^2\) uniformly as \(n\to\infty\) on each compact positive \(y\)-interval, for fixed \(k\). Indeed the three terms converge by the coefficient estimates and the tails are dominated by geometric series. Signs across each of the two simple positive roots of the quadratic locate two distinct negative zeros of \(R_n\), and hence of \(P_n\). Their reciprocals have the indicated scale. For example, for \(k=0\) the two roots of \(P_n\), divided by \(2^n\), approach \(-(1+1/\sqrt2)\) and \(-(1-1/\sqrt2)\). Uniform convergence also holds on small complex disks about the two positive limiting roots by the same geometric bound, so each disk contains exactly one zero with multiplicity for all sufficiently large \(n\) by Rouché's theorem.

## A uniform range

Let \(36\le k\le K_n=\lfloor(n/(100\log n))^{1/3}\rfloor\) and \(1\le y\le 2(k+2)\). Dividing by \(aM^n y^{2k}\), the normalized polynomial has the form

\[
\frac{R_n(-yr^n)}{aM^ny^{2k}}
=1-\bigl(t+1/(k+1)\bigr)y+\frac{t}{k+2}y^2+o(1),
\qquad t=r^k.
\]

The error tends to zero uniformly in the displayed ranges. Here are explicit majorants. Set \(\eta=n/(k+2)^2\). All terms outside the central triple are bounded after normalization, in absolute total, by

\[
2(k+1)^k[2(k+2)]^2
\sum_{d\ge1}(2k+3+d)[2(k+2)e^{-\eta}]^d.
\]

For each of the central three coefficients the terms from nonmaximizing splits have relative base at most \(1-1/M_j\), where \(M_j\le(k+2)^2\). After normalization their aggregate contribution is at most \(3(k+1)^k(2k+3)[2(k+2)]^2e^{-\eta}\). For the maximizing splits use the bound above for \(e(m,h)/(h+1)^m\) on the two factors, where \(m\ge n-k-1\) and \(h+1\le k+2\). Since both ratios are in \([0,1]\), the total error from their replacement by \(1\) is bounded by

\[
8(k+1)^k[2(k+2)]^2
\left(\exp\!\left((n+1)e^{-(n-k-1)/(k+2)}\right)-1\right).
\]

For \(k\ge36\) we have \((k+2)^2<2k^2\), hence \(\eta\ge50 k\log n\). These bounds tend uniformly to zero. For the last one use \((n-k-1)/(k+2)\ge \eta\) once \(n\) is large.

Finally \(1/3<t<3/5\) for \(k\ge36\), by \(-1<k\log(1-1/(k+2))\le-k/(k+2)<-9/10\). The displayed quadratic after normalization is positive at \(y=1\), negative at \(y=8\), and positive at \(y=2(k+2)\), in each case bounded away from zero. For the middle sign, use \(1-8t(1-8/(k+2))<1-(8/3)(1-8/38)<-1\). Its two sign changes therefore survive for all the indicated \(k\). The windows \([r_k^n,2(k+2)r_k^n]\) are pairwise disjoint for large \(n\), since \((r_k/r_{k+1})^n\le e^{-n/(k+2)^2}\).

The finitely many fixed values \(0\le k<36\) have their two sign changes by the local limiting shape. Their windows can be taken as fixed positive multiples of \(r_k^n\) and are also disjoint from each other and from the later windows for large \(n\). Thus there are at least two distinct negative roots for every \(k=0,\ldots,K_n\). This proves the claimed bound. The argument leaves the roots between the extreme scale windows uncontrolled.
