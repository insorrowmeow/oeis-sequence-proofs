"""Extract a negative elementary coefficient for every CPET tree in the census.

Only the pairs (e2,e3) and (e3,e4) are needed through order 38. This uses
Stanley's cut expansion, independently of the colour transfer in verify_survivors.
"""
import json
from functools import cache
from pathlib import Path

from verify_survivors import evaluate, parse, size


def coefficients(tree, q, r):
    n = size(tree)
    radix = 1 << (2 * n + 2)
    # Specialize e_q=1, e_r=radix and all other positive e_j=0.
    # weight[s] = (-1)^(s-1) p_s. Newton's identity gives this recurrence.
    weight = [0] * (n + 1)
    for s in range(1, n + 1):
        weight[s] = (s if s == q else 0) + (s*radix if s == r else 0)
        if s >= q:
            weight[s] -= weight[s-q]
        if s >= r:
            weight[s] -= radix * weight[s-r]

    @cache
    def rooted(t):
        # Entries count weighted cuts, indexed by size of the open root block.
        state = [0, 1]
        for child in t:
            sub = rooted(child)
            closed = sum(weight[j]*v for j,v in enumerate(sub))
            new = [0] * (len(sub) + len(state) - 1)
            for i in range(1, len(state)):
                new[i] += state[i]*closed
                for j in range(1, len(sub)):
                    new[i + j] += state[i] * sub[j]
            state = new
        return state

    value = sum(weight[j]*v for j,v in enumerate(rooted(tree)))
    answer = {}
    for b in range(n // r + 1):
        digit = (value + radix // 2) % radix - radix // 2
        value = (value - digit) // radix
        if digit:
            assert (n - r * b) % q == 0
            answer[((n - r * b) // q, b)] = digit
    assert value == 0
    return answer


def main():
    directory = Path(__file__).resolve().parent
    totals = [0, 0]
    palette_misses = 0
    g10 = '(()(((((((((())))))))))(()()(((((((())))))))))'
    saw_g10 = False
    for line in (directory/'certificates.jsonl').read_text(encoding='utf-8').splitlines():
        row = json.loads(line)
        if row['missing'] is not None:
            continue
        t = parse(row['tree'])
        value = evaluate(t, (0, 33, 74))
        palette_misses += value >= 0
        if row['tree'] == g10:
            saw_g10 = True
            assert value == 4839112505225280810 and row['e32'] == 5
            assert coefficients(t, 3, 4) == {(5, 2): -1268, (1, 5): 1269}
        for i, pair in enumerate(((2, 3), (3, 4))):
            terms = coefficients(t, *pair)
            if i == 0 and row['n'] % 2:
                assert terms.get(((row['n'] - 3) // 2, 1), 0) == row['e32']
            if min(terms.values(), default=0) < 0:
                totals[i] += 1
                break
        else:
            raise ValueError(f"No certificate for {row['tree']}")
    assert totals == [280, 9], totals
    assert saw_g10 and palette_misses == 62
    print(f"Negative {{2,3}} coefficient: {totals[0]}. Negativity first seen with {{3,4}}: {totals[1]}.")
    print(f"Three-colour palette nonnegative on {palette_misses} cases, including G10.")


if __name__ == '__main__':
    main()
