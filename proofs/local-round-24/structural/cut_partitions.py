"""Enumerate connected partition types of a tree and keep one edge-cut witness per type."""
from bisect import bisect_left
from functools import lru_cache
from collections import Counter


@lru_cache(maxsize=250000)
def add(blocks, size):
    i = bisect_left(blocks, size)
    return blocks[:i] + (size,) + blocks[i:]


def cut_table(parents):
    """Vertex 0 is the root; entry i-1 is the parent of vertex i, less than i."""
    n = len(parents) + 1
    children = [[] for _ in range(n)]
    for vertex, parent in enumerate(parents, 1):
        assert 0 <= parent < vertex
        children[parent].append(vertex)
    tables = [None] * n
    for vertex in reversed(range(n)):
        states = {(1, ()): 0}
        for child in children[vertex]:
            joint = {}
            edge = 1 << (child-1)
            for (size, detached), cuts in states.items():
                for (tail, others), mask in tables[child].items():
                    blocks = tuple(sorted(detached + others)) if detached and others else detached or others
                    joint.setdefault((size + tail, blocks), cuts | mask)
                    joint.setdefault((size, add(blocks, tail)), cuts | mask | edge)
            states = joint
            tables[child] = None
        tables[vertex] = states
    return {add(detached, size): cuts for (size, detached), cuts in tables[0].items()}


def types(n, least=1):
    if n == 0:
        yield ()
    for head in range(least, n + 1):
        for rest in types(n-head, head):
            yield (head,) + rest


def replay(parents, mask):
    """Direct component sizes after deleting the edges in mask."""
    group = [0]
    for v, p in enumerate(parents, 1):
        group.append(v if mask >> (v-1) & 1 else group[p])
    return tuple(sorted(Counter(group).values()))


def spider(arms):
    parents = []
    for length in arms:
        vertex = 0
        for _ in range(length):
            parents.append(vertex)
            vertex = len(parents)
    return parents


def nonspider_parents():
    parents = spider((1, 2, 12, 16))
    parents[14] = 8  # Vertex 15 attaches to vertex 8.
    return parents


if __name__ == "__main__":
    for name, parents in [("non-spider", nonspider_parents()),
                          ("spider", spider((1, 2, 12, 16)))]:
        all_masks = cut_table(parents)
        for partition in types(len(parents) + 1):
            assert replay(parents, all_masks[partition]) == partition, partition
        print(name, len(all_masks), "verified partition types")
