"""All counterexample types at the minimum order, by canonical augmentation."""
from collections import defaultdict
from functools import cache
from itertools import permutations, product
from minimal import all_real


def canonical(neighbors):
    size = len(neighbors)
    vertex_groups = defaultdict(list)
    degrees = [v.bit_count() for v in neighbors]
    for i in range(size):
        profile = tuple(sorted(degrees[j] for j in range(size) if neighbors[i] >> j & 1))
        vertex_groups[degrees[i],profile].append(i)
    choices = [permutations(vertex_groups[s]) for s in sorted(vertex_groups)]
    result = None
    for blocks in product(*choices):
        order = [i for block in blocks for i in block]
        labels = {old: u for u, old in enumerate(order)}
        encoding = tuple(sum(1 << labels[v] for v in range(size) if neighbors[w] >> v & 1) for w in order)
        if result is None or encoding < result:
            result = encoding
    return result


def augment(graph, connected_to):
    n = len(graph)
    return tuple(graph[v] | (((connected_to >> v)&1)<<n) for v in range(n)) + (connected_to,)


def packed_counts(graph):
    counts = [1]
    for U in range(1,1<<len(graph)):
        v = U & -U
        other = U-v
        counts.append(counts[other] + 128*counts[other & ~graph[v.bit_length()-1]])
    return counts


@cache
def violates(z):
    p=[]
    while z:
        p.append(z%128)
        z//=128
    if all_real(p):
        return False
    p[1]+=1
    return all_real(p)


def main():
    representatives = {()}
    for n in range(7):
        representatives = {canonical(augment(G,U)) for G in representatives for U in range(1<<n)}
        print(f"{n+1} vertices: {len(representatives)} isomorphism types",flush=True)
    hits = defaultdict(set)
    full = (1<<7)-1
    for G in representatives:
        counts = packed_counts(G)
        for U, restricted in enumerate(counts):
            z = counts[-1]+128*restricted
            if violates(z):
                hits[z].add(canonical(augment(G,full^U)))
    for z, examples in sorted(hits.items()):
        coeffs=[]
        while z:
            coeffs.append(z%128)
            z//=128
        print(f"{coeffs}: {len(examples)} nonisomorphic graphs, sample {min(examples)}")


if __name__=='__main__':
    main()
