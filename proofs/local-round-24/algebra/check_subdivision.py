"""Check the unrestricted single-edge subdivision formulas at and above threshold."""
from random import Random

from marczyk import coefficient, evaluate


def tree_with_ends(u, v, n, rng, branch_bound=None):
    edges = []

    def child(root):
        idx = len(edges) + 1
        edges.append((root, idx))
        return idx

    def end(root, size):
        if size == 1:
            return
        if branch_bound is not None:
            remaining = size - 1
            while remaining:
                limit = min(remaining, branch_bound, size - 2)
                branch_size = rng.randint(1, limit)
                branch = [child(root)]
                for _ in range(branch_size - 1):
                    branch.append(child(rng.choice(branch)))
                remaining -= branch_size
            return
        # At a maximal path's terminal branch vertex, at least two branches
        # lie off that path. Remaining edges may attach anywhere in the end.
        vertices = [root, child(root), child(root)]
        for _ in range(size - 3):
            vertices.append(child(rng.choice(vertices)))

    end(0, u)
    right = 0
    for _ in range(n - u - v + 1):
        right = child(right)
    end(right, v)
    assert len(edges) == n - 1
    return edges


def main():
    rng = Random(2424)
    tested = 0
    for q in range(2, 10):
        u = q + 1
        for v in [1, *range(3, u + 1)]:
            k = 2 if u == v else q
            for extra in (0, 1, 2, q):
                n = q*k + q + 1 + extra
                b = n - q*k
                expected = (1-2*q)*b+2*q if u == v else -(q-1)**(q-1)*b
                actual = coefficient(tree_with_ends(u, v, n, rng), q, b)
                assert actual == expected < 0, (q, u, v, n, actual, expected)
                tested += 1
    print(f"Checked {tested} trees with arbitrary fixed ends at and above the prefix thresholds.")
    extra_tests = 0
    for q in range(2, 10):
        for u in range(q + 1, 2*q + 1):
            for v in [1, *range(3, q + 1)]:
                for extra in (0, 1):
                    n = q*q + u + extra
                    tree = tree_with_ends(u, v, n, rng, q - 1)
                    assert coefficient(tree, q, n-q*q) == -(q-1)**(q-1)*(n-q*q)
                    extra_tests += 1
                for m in range((u+v+q-1)//q, (u+v+q-1)//q + 4):
                    tree = tree_with_ends(u, v, q*m, rng, q - 1)
                    assert evaluate(tree, {q: 1}) == -q*(q-1)**(m-2)
                    extra_tests += 1
            for v in range(q + 1, u + 1):
                for length in (1, 2, 11):
                    n = u + v + length - 1
                    tree = tree_with_ends(u, v, n, rng, q - 1)
                    assert coefficient(tree, q, n-q) == -n
                    extra_tests += 1
    print(f"Checked {extra_tests} further optimized-q, rectangular and two-part identities.")


if __name__ == '__main__':
    main()
