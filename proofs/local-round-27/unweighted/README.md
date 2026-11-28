# Exact finite checks for the Jacobi–Stirling descent polynomials

We use the normalization of Ma and Wang, in which the constant coefficient of
$A_{k,i}$ is $\binom{k}{i}$. Gessel, Lin and Zeng's numerator is $tA_{k,i}(t)$.
For degrees differing by one, strict interlacing means that the larger
polynomial has one simple root in each of the gaps between consecutive roots
of the smaller polynomial and in each of the two outer intervals.

| Check | Verified range | Output |
| --- | --- | --- |
| Every adjacent pair $A_{k,i+1}, A_{k,i}$ strictly interlaces, with simple negative roots | $1\le k\le65$, all $0\le i<k$. This covers 2,145 pairs and 2,210 distinct indices $(k,i)$, including 1,770 indices outside the seven known families | [rows.log](rows.log) |
| The sufficient comparison in Ma and Wang's Remark 1 holds, with $D_{3k-7}A_{k-1,4}$ strictly interlacing $A_{k-2,0}$ | Every $5\le k\le110$ | [remark.log](remark.log) |
| Independent verification of every adjacent pair by a second algorithm | $1\le k\le24$, 300 pairs | [portable.log](portable.log) |

## Reproduction

The recorded environment was Python 3.14.3 with python-flint 0.9.0 linked
against FLINT 3.6.0. Run in this directory. The first two commands use
python-flint. The third requires only Python's standard library.

```shell
python check_rows.py 65
python check_remark.py 110
python portable_sturm.py 24
```

On a fresh environment, install the first two scripts' dependency using
`python -m pip install python-flint==0.9.0`. The scripts can also use the
workspace's existing copy. The bounds may be replaced by smaller positive
integers for a shorter run. These calculations address finite ranges.

## Why the certificates work

The first two scripts build integer polynomials using the insertion recurrence
of [Ma and Wang](https://arxiv.org/html/2610.03111v1), with
$D_Lf=(1+Lt)f+t(1-t)f'$. Approximate roots suggest separating rational
points. The code checks exact polynomial signs at the points and verifies
that precisely the intended polynomial changes sign in each successive
interval. The number of intervals assigned to each polynomial equals its
degree. Hence each interval contains one simple real root of its assigned
polynomial, and all roots have been counted.

The independent script starts from $[z^i]\operatorname{JS}(n+k,n;z)$,
computing these diagonal coefficients from the defining Jacobi–Stirling
recurrence. It multiplies their generating series by
$(1-t)^{3k-i+1}$ and removes the common factor $t$, as in
[Gessel, Lin and Zeng](https://arxiv.org/abs/1201.0622). It then computes the
primitive signed Euclidean chain of each neighboring pair using only integer
arithmetic. Degrees drop by one and leading coefficients remain positive at
every step. In the identity $f=qg-ch$, where $c>0$ and $h$ is the next
primitive polynomial, the sign of $f$ at each root of $g$ is opposite to
the sign of $h$. Starting from the terminal linear polynomial and positive
constant proves strict interlacing up the chain. Positivity of all original
coefficients excludes zero and positive roots.
