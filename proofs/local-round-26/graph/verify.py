"""Check two witnesses directly by enumerating the subsets of both graphs."""
from fractions import Fraction
from itertools import combinations
from minimal import all_real

SPARSE = [(4,5),(5,7),(4,7),(3,7),(2,3),(2,6),(0,6),(1,6)]
DENSE = [(0,2),(1,2),(1,3),(0,4),(1,4),(3,4),
         (4,5),(2,6),(0,7),(1,7),(2,7),(3,7)]

def independence(n, edges):
    pairs = {frozenset(edge) for edge in edges}
    counts = [sum(all(frozenset(e) not in pairs for e in combinations(s, 2))
                  for s in combinations(range(n), k)) for k in range(n+1)]
    while counts[-1] == 0:
        counts.pop()
    return counts

def laguerre(coefficients, x):
    value = first = second = 0
    for coefficient in reversed(coefficients):
        value, first, second = coefficient+x*value, value+x*first, 2*first+x*second
    return first**2-value*second

def main():
    for edges, target, x, obstruction in [
        (SPARSE, [1,8,20,17,5], Fraction(-3,2), Fraction(-321,16)),
        (DENSE, [1,8,16,10,2], -2, -8),
    ]:
        p = independence(8, edges)
        q = independence(9, edges+[(i,8) for i in range(8)])
        assert p == target and q == [p[0],p[1]+1,*p[2:]]
        assert laguerre(p,x) == obstruction
        assert not all_real(p) and all_real(q)
        print(f"{len(edges)} edges: I={p}, I+x={q}, Laguerre({x})={obstruction}.")

if __name__ == "__main__":
    main()
