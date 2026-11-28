"""Independent integer-only interlacing check. Uses Python's standard library.

The input polynomials are generated from the Jacobi--Stirling diagonal, then
signed primitive polynomial remainders certify each adjacent interlacing.
The operation sizes grow rapidly, so a moderate bound is the default.
"""
import argparse
from math import comb, gcd


def diagonal_rows(maximum):
    # p_{k,i}(n) = [z^i] JS(n+k,n;z). The generating function denominator
    # gives the numerator coefficients by the binomial convolution below.
    bound = 2 * maximum
    old = [[1] * (bound+1)]
    for k in range(1, maximum+1):
        diagonal, row = [], []
        for i in range(k+1):
            f = [0]
            for n in range(1,bound+1):
                keep = n*n*old[i][n] if i < k else 0
                drop = n*old[i-1][n] if i else 0
                f.append(f[-1] + keep + drop)
            diagonal.append(f)
            m = 3*k-i+1
            powers = [(-1)**j * comb(m,j) for j in range(min(m,bound)+1)]
            a = [sum(powers[j]*f[d+1-j] for j in range(min(m,d+1)+1))
                 for d in range(2*k-i)]
            if not all(v > 0 for v in a) or a[0] != comb(k,i):
                raise ArithmeticError(f"degree/coefficient mismatch at {k=}, {i=}")
            row.append(a)
        yield k, row
        old = diagonal


def primitive(v):
    factor = gcd(*v)
    if factor == 0:
        raise ArithmeticError("unexpected zero signed remainder")
    return [x//factor for x in v]


def verify_interlacing(f, g):
    # Starting at a positive constant, reverse induction on the signed
    # Euclidean chain puts a simple zero in every gap and in the two outer
    # intervals. Every original coefficient is positive, hence roots < 0.
    f, g = primitive(f), primitive(g)
    while len(g) >= 2:
        if len(f) != len(g) + 1 or f[-1] <= 0 or g[-1] <= 0:
            raise ArithmeticError("improper degree/sign in Euclidean chain")
        lead, top = g[-1], f[-1]
        b = f[-2]*lead-top*g[-2]
        # Minus lead(g)^2 times the remainder of f modulo g.
        raw = [b*g[j]+(lead*top*g[j-1] if j else 0)-lead*lead*f[j]
               for j in range(len(g)-1)]
        if raw[-1] <= 0:
            raise ArithmeticError("pair does not strictly interlace")
        f, g = g, primitive(raw)
    if len(f) != 2 or f[-1] <= 0 or g != [1]:
        raise ArithmeticError("unexpected Euclidean base case")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("max_k", nargs="?", type=int, default=15)
    for k, row in diagonal_rows(parser.parse_args().max_k):
        for f,g in zip(row,row[1:]):
            verify_interlacing(f,g)
        print(f"k={k}: {k} independent signed-remainder certificates", flush=True)
