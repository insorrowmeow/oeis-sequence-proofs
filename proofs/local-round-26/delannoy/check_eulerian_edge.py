"""Exact sign checks for the negative root windows of the Eulerian square."""
from fractions import Fraction


def eulerian_rows(n):
    rows = [[1]]
    for m in range(1, n + 1):
        prev = rows[-1] + [0]
        rows.append([0] + [(m-k+1)*prev[k-1]+k*prev[k] for k in range(1,m+1)])
    return rows


def reversed_square(n):
    rows = eulerian_rows(n)
    return [sum(rows[n][s]*rows[s][n-j] for s in range(n-j,n+1)) for j in range(n)]


def sign_at_negative(coeffs, t):
    # The denominator is positive. Horner's rule after clearing denominators.
    num, den = -t.numerator, t.denominator
    total, multiplier = 0, 1
    for c in reversed(coeffs):
        total = total * num + c * multiplier
        multiplier *= den
    return (total > 0) - (total < 0)


def main():
    n = 150
    coeffs = reversed_square(n)
    previous = 0
    for k in range(5):
        r = Fraction(k+1,k+2)
        t = r**k
        b = t+Fraction(1,k+1)
        c = t/(k+2)
        ys = [1/(2*b), b/(2*c), 2*b/c]
        points = [y*r**n for y in ys]
        assert previous < points[0] < points[1] < points[2]
        signs = [sign_at_negative(coeffs,z) for z in points]
        assert signs == [1,-1,1], (n,k,signs)
        previous = points[-1]
        print(f"Row {n}, cluster {k}, exact reversed-polynomial signs {signs}")
    print("Ten distinct negative roots isolated in disjoint rational intervals.")


if __name__ == "__main__":
    main()
