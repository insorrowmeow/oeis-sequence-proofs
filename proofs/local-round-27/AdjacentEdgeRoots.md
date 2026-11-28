# Interlacing of the roots nearest zero

This calculation uses the coefficient estimates and circle counts from the
local note EdgeRoots.md. Fix an order \(k\). With its notation let
\(p=i/k\), \(d=2k-i\), and let \(R_j(i)\) be the modulus of the \(j\)-th
root of \(A_{k,i}\) nearest zero, counted with multiplicity. In the range
below these roots are simple and negative.

**Proposition.** Put \(m=\max(0,\lfloor(k/1024)^{1/3}\rfloor-1)\). For
\(0\le i<k\) and \(1\le j\le m\) one has \(R_j(i)<R_j(i+1)\).
For \(1\le j<m\) one also has \(R_j(i+1)<R_{j+1}(i)\).
Thus the initial \(m\) roots of the two neighboring polynomials alternate,
uniformly over all \(i\).

In fact, for \(k\ge1024(j+1)^3\) put
\[
s_j(i)=\left(\frac{j}{j+1}\right)^d\frac{B_j(p)}{B_{j+1}(p)},\qquad
\eta=\frac{(j+1)^2}{k},\qquad \epsilon=32\eta .
\]
We prove \(\lvert\log(R_j(i)/s_j(i))\rvert<\epsilon\).

Take \(u=\pm\epsilon\), let \(r=s_j(i)e^u\), and write
\(\beta_n=B_n(p)n^d r^n\). By construction
\(\beta_{j+1}/\beta_j=e^u\). For \(n\ge j+1\), the bound
\(1\le B_{n+1}/B_n\le e\) gives
\[
\frac{\beta_{n+1}}{\beta_n}
\le e^{1+\epsilon}\left(1-\frac{1}{(j+1)^2}\right)^d .
\]
For \(2\le n\le j\) the backward ratio is bounded by
\(e^{1+\epsilon}(1-1/j^2)^d\). Both bounds are at most
\(q=\exp(2-d/(j+1)^2)<1\). Thus the sum of all outer terms of the
generating series at \(-r\), apart from indices \(j,j+1\), after division
by \(\binom{k}{i}\beta_j\), is bounded in absolute value by
\[
(1+e^\epsilon)\frac{q}{1-q}\le 6\eta .
\]
Indeed \(1+e^\epsilon<3\) and \(1/(e^v-1)\le1/v\) with
\(v=d/(j+1)^2-2\ge1/(2\eta)\).

The magnitudes of the two central terms, in these same units, are in
\([1-\eta,1]\) and \(e^u[1-\eta,1]\). At \(u=+\epsilon\) the second exceeds
the first by at least \(\epsilon-2\eta\), since \(1+\epsilon\le e^\epsilon<2\).
At \(u=-\epsilon\) the first exceeds the second by at least
\(\epsilon/2-\eta\), since \(e^{-\epsilon}\le1-\epsilon/2\) for
\(0\le\epsilon\le1\). Both differences exceed \(6\eta\).
These two terms have opposite signs, so the generating series changes sign.

Both radii belong to \((e^{-d/j},e^{-d/(j+1)})\). Indeed the lower gap in
logarithmic coordinates is at least \(d/(2(j+1)^2)-1-\epsilon>0\), and the
upper gap is at least \(d/(2(j+1)^2)-\epsilon>0\). Here we used
\(x-\log(1+x)\ge x^2/[2(1+x)]\) and
\(\log(1+x)-x/(1+x)\ge x^2/[2(1+x)^2]\), obtained by integration.
The circle count gives exactly one root in this annulus and exactly
\(j-1\) roots inside its inner circle, proving the localization claim.

It remains to compare adjacent parameters. From the defining product,
\[
0\le\partial_p\log B_n(p)
=\sum_{a=1}^{n-1}\frac{a/n}{1+(1-p)a/n}\le(n-1)/2.
\]
Increasing \(p\) by \(1/k\) changes \(\log(B_j/B_{j+1})\) by at
most \(j/k\) in magnitude. Consequently
\(\log s_j(i+1)-\log s_j(i)\ge\log(1+1/j)-j/k>2\epsilon\).
This last strict inequality follows from \(\log(1+1/j)\ge1/(j+1)\)
and \(k\ge1024(j+1)^3\). For the other order relation,
\[
\log s_{j+1}(i)-\log s_j(i+1)
\ge d[-\log(1-1/(j+1)^2)]-\log(1+1/j)-1
\ge d/(j+1)^2-2 .
\]
For \(j<m\) this exceeds the sum of the two localization errors, since
both are at most \(1/32\) and \(d/(j+1)^2\ge1024(j+1)\).
The claimed strict interlacing follows.
