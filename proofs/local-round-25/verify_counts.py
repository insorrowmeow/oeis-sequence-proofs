"""Recover h* from lattice-point counts in the actual independence polytope."""
import argparse
from math import comb


def cap_violation(t, n, r):
    """Count points with total at most 2t whose class of size r exceeds t."""
    if t == 0:
        return 0
    # The sum over the remaining coordinates, including the slack, is j<t.
    term = comb(2 * t + r - 1, r - 1)
    total = term
    for j in range(t - 1):
        term = term * (j + n - r + 1) * (2 * t - j) // ((j + 1) * (2 * t - j + r - 1))
        total += term
    return total


def ehrhart_counts(parts):
    n = sum(parts)
    return [
        comb(2 * t + n, n) - sum(cap_violation(t, n, r) for r in parts)
        for t in range(n + 1)
    ]


def hstar(parts):
    n = sum(parts)
    counts = ehrhart_counts(parts)
    differences = [(-1) ** k * comb(n + 1, k) for k in range(n + 1)]
    h = [sum(differences[k] * counts[j - k] for k in range(j + 1)) for j in range(n + 1)]
    while h and h[-1] == 0:
        h.pop()
    return h


def jets(h, x):
    """Evaluate a polynomial and its first two derivatives in integer arithmetic."""
    p, dp, ddp = 0, 0, 0
    for c in reversed(h):
        ddp = ddp * x + 2 * dp
        dp = dp * x + p
        p = p * x + c
    return p, dp, ddp


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--parts", type=int, nargs="+", default=[3, 561, 600])
    parser.add_argument("--point", type=int, default=-661)
    args = parser.parse_args()
    h = hstar(args.parts)
    p, dp, ddp = jets(h, args.point)
    value = dp ** 2 - p * ddp
    print(f"Class sizes {args.parts}; degree {len(h) - 1}; evaluation point {args.point}.")
    print(f"Laguerre expression is negative: {value < 0}; bit length {abs(value).bit_length()}.")
    assert value < 0
    if args.parts == [3, 561, 600] and args.point == -661:
        from independence import coefficients
        assert h == coefficients(561, 600)
        assert p > 0 and 2 * abs(dp) < 3 * p and ddp > 3 * p
        assert -223 * p**2 < 100 * value < -222 * p**2
        print("All 565 coefficients agree with the independent binomial formula.")
        print("Exact bounds: -2.23 < (H'^2 - H H'')/H^2 < -2.22.")


if __name__ == "__main__":
    main()
