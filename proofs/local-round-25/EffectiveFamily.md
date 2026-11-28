# A finite-moment proof for an explicit infinite family

**Theorem.** For every integer $a\ge29492$ the independence polytopes of the rank-two matroids with parallel-class sizes $(3,a,a+31)$, $(2,1,a,a+31)$, and $(1,1,1,a,a+31)$ have an Ehrhart numerator with a nonreal zero.

The proof uses only the highest eleven coefficients and the first ten Newton sums. Its auxiliary polynomial has degree five. All numerical sign checks are rational. [Standalone verifier](limit_families.py)

## The coefficients near the leading term

The following derivation also explains the choice of test. Temporarily let $s$ denote the total size of the other classes and let $b=a+\delta$, $\delta\ge s$. Write $\kappa=\delta-s+1$, $n=a+b+s$, and $d=a+s$. For large $a$ (in particular in the stated range), $b\ge n/2$, so $d$ is the degree. Indeed the codegree is the least height $t$ of an interior lattice point of the independence polytope. It equals $1+\max(b,\lfloor n/2\rfloor)$, since every coordinate is at least one, each class sum is less than $t$, and the total sum is less than $2t$. All ones attain these inequalities at that height.

In the rank-two coefficient formula the unrestricted ambient set consists of the $n$ elements and one slack element $z$. The coefficient in degree $j$ starts with all subsets of size $2j$, then subtracts for each class $C$ the ones choosing at least $j+1$ elements from $C\cup\{z\}$. The subtracted sets for different classes are disjoint, since only $z$ is shared. This is Fu's (2.1)–(2.2) after adding a singleton class to the base polytope and reversing its $t$ correction. [Fu’s counting formulas](https://arxiv.org/html/2609.37439v1#S2)

Take $j=d-k>s$. A class of size at most $s$ never imposes a restriction. Let $e\in\{0,1\}$ record whether $z$ is selected and let $t$ of the $s$ small elements be selected. The numbers chosen in the two large classes may each be at most $j-e$, so their deficits from $j-e$ are $i$ and $t-e-i$. This gives the exact count

$$
h_{d-k}=\sum_{e=0}^1\sum_{t=e}^s\binom{s}{t}
\sum_{i=0}^{t-e}\binom{a}{k-s+e+i}
\binom{a+\delta}{k+\kappa-1+t-i}.
$$

A negative lower index contributes zero. In particular $h_d=\binom{a+\delta+1}{\kappa}$. This expression is the same for every partition of the small elements into parallel classes. As $a$ grows with $s,\delta,k$ fixed, the highest power of $a$ comes from $e=1,t=s$. Dividing by $a^{2k}h_d$ and replacing $i$ by $s-1-i$ gives

$$
B_k=\lim_{a\to\infty}\frac{h_{d-k}}{h_d a^{2k}}
=\kappa!\sum_{i=0}^{\min(k,s-1)}
\frac{1}{(k-i)!(k+\kappa+i)!}.
$$

## A sum of squares

Let $s=3,\delta=31,\kappa=29$. Scale the roots $r_i$ of the original polynomial to $y_i=500r_i/a^2$. The coefficients of the resulting monic polynomial, in decreasing degree, start with $c_0=1$ and $c_j=(500/a^2)^j h_{d-j}/h_d$. Newton's identities recover $p_j=\sum_i y_i^j$ from their first $j$ values by

$$
p_j=-jc_j-\sum_{i=1}^{j-1}c_i p_{j-i}.
$$

Use $f(y)=12y+134y^2+386y^3+393y^4+128y^5$. The quantity $S(a)=\sum_i f(y_i)^2$ depends only on $p_1,\dots,p_{10}$. If all roots were real, $S(a)$ would be nonnegative. Substituting $c_j=500^j B_j$ into the finite recurrence gives

$$
\lim_{a\to\infty} S(a)=
-\frac{1054407978478990104362886153411475625}
{296042917536185121833740747374020184}<-3 .
$$

This already proves eventual failure for all three ways to partition the three small elements.

The kernel of Lean 4.19 also checks the displayed fraction and its strict bound without axioms. To work over integers it scales every root by the common multiple $Q=41!\,10!$. For $1\le j\le10$ and $0\le i\le\min(j,2)$, the denominator $(j-i)!(29+j+i)!$ divides $Q$, so the integer divisions in the definition of the scaled coefficients are exact. The code multiplies the final identity by $Q^{10}$ to undo the scaling. [Lean arithmetic certificate](LimitSign.lean)

## An effective threshold

We show that $W(a)=-a^{20}(a+32)^{10}S(a)$ agrees with a polynomial in $a$ of degree at most 30. In the exact high-coefficient formula the second lower binomial index $l=k+\kappa-1+t-i$ satisfies $l\ge\kappa-1$. Consequently

$$
(a+\delta+1)\frac{\binom{a+\delta}{l}}{\binom{a+\delta+1}{\kappa}}
=\frac{\kappa!}{l!}\prod_{j=0}^{l-\kappa}(a+\delta+1-\kappa-j)
$$

is a polynomial of degree $l-\kappa+1$, allowing an empty product. On multiplying by the first binomial, the total degree is at most $2k+1$. Thus $c_k=P_k(a)/[a^{2k}(a+32)]$ for a polynomial $P_k$ of degree at most $2k+1$. Write $D=a^2(a+32)$. Each $c_k$ for $k\ge1$ has denominator $D^k$ and numerator of degree at most $3k$. Newton's recurrence shows the same for $p_k$. It follows that multiplying $S(a)$ by $D^{10}$ gives the claimed polynomial degree bound.

With $A=29492$, the verifier uses the displayed binomial counts and rational Newton recurrence to compute $W(A),\dots,W(A+31)$. The forward differences $\Delta^jW(A)$ for $0\le j\le30$ are all strictly positive. For every integer $l\ge0$, Newton interpolation then gives

$$
W(A+l)=\sum_{j=0}^{30}\binom lj\Delta^jW(A)>0.
$$

Since $D>0$, the sum of squares is strictly negative for all the claimed parameters. The independent test at $A-1$ gives $W(A-1)<0$. The threshold applies to this particular certificate.
