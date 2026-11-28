"""Exact cross-checks of the weighted result from the path-count definition."""
from fractions import Fraction
from math import comb


def paths(a, n, k):
    return sum(comb(n-j, j)*comb(n-2*j, k-j)*a**j
               for j in range(min(k,n-k)+1))


def square_row(a, b, n):
    return [sum(paths(a,n,j)*paths(b,j,k) for j in range(k,n+1)) for k in range(n+1)]


def negative_simple_roots(coefficients):
    p = list(map(Fraction,coefficients))
    q = [i*p[i] for i in range(1,len(p))]
    at_zero, at_minus_infinity = [], []
    while True:
        if p[0]:
            at_zero.append(p[0]>0)
        at_minus_infinity.append(p[-1]*(-1)**(len(p)-1)>0)
        if not q:
            break
        r = p[:]
        while len(r) >= len(q):
            factor = r[-1]/q[-1]
            start = len(r)-len(q)
            for i,c in enumerate(q):
                r[start+i] -= factor*c
            while r and not r[-1]:
                r.pop()
        p,q = q,[-c for c in r]
    def changes(signs):
        return sum(a!=b for a,b in zip(signs,signs[1:]))
    return len(p)==1 and changes(at_minus_infinity)-changes(at_zero)==len(coefficients)-1


if __name__ == "__main__":
    for a,b in [(1,1),(1,Fraction(1,3)),(Fraction(1,7),2),(12,Fraction(3,5))]:
        for n in range(1,15):
            assert negative_simple_roots(square_row(a,b,n)),(a,b,n)
    print("All 56 weighted rows have exactly n distinct negative roots.")
