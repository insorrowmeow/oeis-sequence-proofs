"""Recompute the coefficient estimates in EdgeRoots.md using exact rationals."""

from fractions import Fraction
from math import comb, prod


def product_bound(n, p):
    return prod(1 / ((1 - q) * (1 + (1 - p) * q))
                for q in (Fraction(a, n) for a in range(1, n)))


def main():
    max_k = 36
    # Initially the alphabet of positive indices is empty.
    table = [[0 for _ in range(k + 1)] for k in range(max_k + 1)]
    table[0][0] = 1
    cases = 0
    for n in range(1, 13):
        for k in range(1, max_k + 1):
            for i in range(k + 1):
                # Complete homogeneous recurrence. The row k-1 already
                # includes index n, which may be used more than once.
                if i < k:
                    table[k][i] += n*n * table[k-1][i]
                if i > 0:
                    table[k][i] += n * table[k-1][i-1]

                p = Fraction(i, k)
                coefficient = Fraction(table[k][i], comb(k, i)*n**(2*k-i))
                bound = product_bound(n, p)
                neighbor = product_bound(n + 1, p)
                if not (1 - Fraction(n*n, k)) * bound <= coefficient <= bound:
                    raise ArithmeticError((n, k, i, coefficient, bound))
                if not bound <= neighbor <= (1 + Fraction(1, n))**n * bound:
                    raise ArithmeticError((n, k, i, bound, neighbor))
                cases += 1
    print(f"Verified the coefficient and neighboring-product bounds in {cases} cases.")


if __name__ == '__main__':
    main()
