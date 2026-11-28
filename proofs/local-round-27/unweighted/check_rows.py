"""Exact adjacent interlacing certificates for the Gessel--Lin--Zeng triangle.

python-flint locates candidate cuts. Only integer-polynomial signs at rational
points are used to accept a row. Run with a positive maximum row index.
"""
import argparse
from fractions import Fraction
from math import comb
from pathlib import Path
import sys

if not __debug__:
    raise RuntimeError("Run without Python -O so that all certificate checks execute")

try:
    from flint import fmpq, fmpz_poly
except ImportError:
    # This workspace has an unpacked python-flint wheel in work/spectral-runtime.
    # Outside this checkout install python-flint normally.
    bundled = next((root / "work" / "spectral-runtime" for root in Path(__file__).resolve().parents
                    if (root / "work" / "spectral-runtime" / "flint").is_dir()), None)
    if bundled is None:
        raise
    sys.path.insert(0, str(bundled))
    from flint import fmpq, fmpz_poly


def insert(poly, length):
    return fmpz_poly([(j + 1) * poly[j] + (length - j + 1) * (poly[j - 1] if j else 0)
                      for j in range(poly.degree() + 2)])


def advance(row, k):
    zero = fmpz_poly([])
    next_row = []
    for i in range(k+1):
        keep = insert(row[i], 3*k-i-3) if i < k else zero
        drop = row[i-1] if i else zero
        next_row.append(insert(keep+drop, 3*k-i-2))
    return next_row


def approximate(poly):
    return sorted(float(z.real) for z, multiplicity in poly.complex_roots()
                  for _ in range(multiplicity))


def certify_pair(big, small, roots_big, roots_small):
    # Each of the d+(d-1) open intervals must contain a different root. Their
    # labels specify which polynomial changes sign, so the degree bounds force
    # all roots to be real, simple, negative, distinct and strictly alternating.
    assert len(roots_big) == big.degree() == small.degree()+1 == len(roots_small)+1
    ordered = [value for pair in zip(roots_big, roots_small) for value in pair] + roots_big[-1:]
    assert all(a < b for a, b in zip(ordered, ordered[1:])) and ordered[-1] < 0
    left = Fraction.from_float(2 * ordered[0])
    right = Fraction(0)
    cuts = [left] + [Fraction.from_float((a + b) * 0.5) for a, b in zip(ordered, ordered[1:])] + [right]
    assert all(x < y for x, y in zip(cuts, cuts[1:]))
    for poly, parity in [(big, 0), (small, 1)]:
        previous = None
        for j, q in enumerate(cuts):
            value = poly(fmpq(q.numerator, q.denominator))
            assert value != 0
            current = value > 0
            if previous is not None:
                assert (previous != current) == ((j - 1) % 2 == parity)
            previous = current


def verify(max_k):
    row = [fmpz_poly([1])]
    total = 0
    outside = 0
    for k in range(1, max_k + 1):
        row = advance(row, k)
        for i, p in enumerate(row):
            assert p.degree() == 2*k-i-1 and p[0] == comb(k,i)
        roots = [approximate(p) for p in row]
        for i in range(k):
            certify_pair(row[i], row[i+1], roots[i], roots[i+1])
        total += k+1
        outside += len(set(range(k + 1)) - {0,1,2,3,k-2,k-1,k})
        print(f"k={k}: {k} strict interlacings; cumulative polynomials={total}, "
              f"outside known families={outside}", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("max_k", type=int)
    verify(parser.parse_args().max_k)
