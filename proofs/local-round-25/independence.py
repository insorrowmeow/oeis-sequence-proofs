"""Exact Laguerre-inequality certificate for Ferroni's independence assertion."""
from fractions import Fraction
from math import comb


def choose(n, k):
    return comb(n, k) if 0 <= k <= n else 0


def coefficients(a, b):
    # Rank-two parallel classes (3,a,b). The added singleton yields m elements.
    d = a + 3
    m = a + b + 4
    delta = b - a
    return [
        choose(d, j) * choose(d + delta - 2, j)
        + choose(d - 1, j) * choose(d + delta - 2, j - 1)
        + choose(d - 2, j) * choose(d + delta - 1, j - 1)
        - sum(choose(k, j) * choose(m-k-1, j-1) for k in range(j, 4))
        for j in range(d+1)
    ]


def jet(coeff, x):
    """Q(x), Q'(x), Q''(x), with Q=reverse(h)(-x/d²)/leading(h)."""
    d = len(coeff) - 1
    p, f, s = 0, 0, 0
    scale = Fraction(-1, d*d)
    y = x * scale
    for h in coeff:
        p, f, s = h+y*p, p+y*f, 2*f+y*s
    return p/coeff[-1], scale*f/coeff[-1], scale**2*s/coeff[-1]


def main():
    h = coefficients(561, 600)
    assert len(h) == 565 and h[0] == 1 and h[-1] == comb(601,564)
    p, f, s = jet(h, 481)
    assert p > Fraction(3,10**12)
    assert abs(f) < Fraction(5,10**12)
    assert s > Fraction(1,10**11)
    assert f*f < p*s
    value = first = second = 0
    for c in reversed(h):
        value, first, second = c-661*value, value-661*first, 2*first-661*second
    assert first*first < value*second
    print("Degree:", len(h)-1)
    for val in [p,f,s,f*f-p*s]:
        print(f"{float(val):.12g}")


if __name__ == "__main__":
    main()
