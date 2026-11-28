"""Check the implication of Levit and Mandrescu on all graphs with <=7 vertices.

Evaluate independence polynomials at 128, an exact coefficient packing because
every independent-set count of such a graph is at most binom(7,3)=35.
Uses only the standard library.
"""
from itertools import combinations
from fractions import Fraction


def all_real(coefficients):
    """Count the distinct real roots by the exact signed Sturm remainders."""
    p = list(map(Fraction, coefficients))
    q = [i*c for i, c in enumerate(p) if i > 0]
    signs_pos = []
    signs_neg = []
    while True:
        leading_sign = 1 if p[-1] > 0 else -1
        signs_pos.append(leading_sign)
        signs_neg.append(leading_sign * (-1)**(len(p)-1))
        if not q:
            break
        remainder = p[:]
        while len(remainder) >= len(q):
            offset = len(remainder) - len(q)
            ratio = remainder[-1] / q[-1]
            for i, c in enumerate(q):
                remainder[offset+i] -= ratio * c
            while remainder and remainder[-1] == 0:
                remainder.pop()
        p, q = q, [-c for c in remainder]
    def variations(signs):
        return sum(a != b for a, b in zip(signs, signs[1:]))
    # Last member p is a nonzero scalar multiple of gcd(f,f').
    # Subtracting its degree gives the degree of the squarefree part.
    return variations(signs_neg) - variations(signs_pos) == len(coefficients) - len(p)


def adjacency(n, encoding):
    masks = [0] * n
    for k, (u, v) in enumerate(combinations(range(n), 2)):
        if (encoding >> k) & 1:
            masks[u] |= 1 << v
            masks[v] |= 1 << u
    return masks


def unpack(z):
    coefficients = []
    while z:
        coefficients.append(z % 128)
        z //= 128
    return coefficients


def collect(n):
    # Enumerate n-1 old vertices, then attach the last one with
    # arbitrary non-neighborhood W. Its occurrence contributes x*I(G[W]).
    if not n:
        return {1}, 1
    packed = set()
    order = n - 1
    old_graphs = 1 << (order * (order-1) // 2)
    for graph in range(old_graphs):
        neighbors = adjacency(order, graph)
        vals = [1]
        for vertices in range(1, 1 << order):
            distinguished = vertices & -vertices
            rest = vertices ^ distinguished
            vals.append(vals[rest] + 128 * vals[rest & ~neighbors[distinguished.bit_length()-1]])
        base = vals[-1]
        packed.update(base + 128 * v for v in vals)
    return packed, old_graphs * (1 << order)


def main():
    for order in range(8):
        packed, graph_count = collect(order)
        for z in sorted(packed):
            assert all_real(unpack(z)) or not all_real(unpack(z+128)), (order,unpack(z))
        print(f"{order} vertices: {graph_count} labelled graphs, {len(packed)} distinct polynomials.")


if __name__ == "__main__":
    main()
