"""Independent coefficient extraction via Stanley's power-sum expansion.
Run from any directory with Python 3. No third-party packages are needed.
"""
def components(tree, removed=-1, mask=None):
    adj = [[] for _ in range(1 + len(tree))]
    for index, (a, b) in enumerate(tree):
        if removed in (a, b) or (mask is not None and not mask >> index & 1):
            continue
        adj[a].append(b)
        adj[b].append(a)
    seen = {removed}
    parts = []
    for root in range(len(adj)):
        if root in seen:
            continue
        seen.add(root)
        stack = [(root, 0)]
        sides = [[], []]
        while stack:
            vertex, side = stack.pop()
            sides[side].append(vertex)
            for child in adj[vertex]:
                if child not in seen:
                    seen.add(child)
                    stack.append((child, 1-side))
        parts.append(sides)
    return parts


def signed_formula(tree):
    n = len(tree) + 1
    sides, = components(tree)
    majority, minority = sorted(sides, key=len, reverse=True)
    if len(majority) != len(minority) + 1:
        return None
    signs = {v: 1 for v in majority} | {v: -1 for v in minority}
    total = -1
    for v in range(n):
        forest = components(tree, removed=v)
        if all((len(a) + len(b)) % 2 == 0 for a, b in forest):
            total += signs[v] * 2**len(forest)
    return total


def stanley(tree):
    """Newton's identity with e2=1, e3=t, all others zero, modulo t²."""
    n = len(tree) + 1
    p = [(3, 0), (0, 0), (-2, 0)]
    for j in range(3, n+1):
        p.append((-p[j-2][0], -p[j-2][1] + p[j-3][0]))
    total = 0
    for mask in range(1 << len(tree)):
        c0, c1 = (-1)**mask.bit_count(), 0
        for a,b in components(tree,mask=mask):
            t0,t1 = p[len(a)+len(b)]
            c0,c1 = c0*t0,c0*t1+c1*t0
        total += c1
    return total


def canonical(tree):
    adj = [[] for _ in range(len(tree)+1)]
    for a,b in tree:
        adj[a].append(b)
        adj[b].append(a)
    def rooted(i,parent):
        return "("+"".join(sorted(rooted(j,i) for j in adj[i] if j!=parent))+")"
    return min(rooted(i,-1) for i in range(len(adj)))


def unlabelled(n):
    trees=[[]]
    for k in range(1,n):
        next_trees={}
        for tree in trees:
            for v in range(k):
                extended=tree+[(v,k)]
                next_trees[canonical(extended)] = extended
        trees=list(next_trees.values())
    return trees


def subdivide(tree, counts):
    result=[]
    fresh=len(tree)+1
    for (u,v), k in zip(tree,counts,strict=True):
        chain=[u,*range(fresh,fresh+2*k),v]
        result.extend(zip(chain,chain[1:]))
        fresh+=2*k
    return result


def expansion_slope(tree, index):
    a,b=tree[index]
    A,B=components(tree)[0]
    majority=max((A,B),key=len)
    for even,odd in ((a,b),(b,a)):
        for p,q in components(tree,mask=((1<<len(tree))-1) ^ (1<<index)):
            lot=p+q
            if even in lot and len(lot)%2==0:
                return 4 if odd in majority else -4
    raise AssertionError("edge lacks an odd endpoint")


if __name__ == "__main__":
    counts=[]
    for n in (3,5,7,9,11):
        trees=unlabelled(n)
        checked=0
        for tree in trees:
            base=signed_formula(tree)
            if base is None:
                continue
            checked+=1
            assert base==stanley(tree),(tree,base,stanley(tree))
            slopes=[expansion_slope(tree,k) for k in range(n-1)]
            increments=[(k+1)%3 for k in range(n-1)]
            expected=base+sum(a*b for a,b in zip(increments,slopes))
            assert signed_formula(subdivide(tree,increments))==expected
        counts.append((n,len(trees),checked))
    print("order, unlabelled trees, balanced trees independently verified:", counts)
