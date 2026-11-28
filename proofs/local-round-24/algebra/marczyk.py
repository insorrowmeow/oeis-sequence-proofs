"""Exact signed edge-subset recursion for arbitrary elementary evaluations."""
from fractions import Fraction
from random import Random


def marked_tree(connector=73):
    tree = []
    def arm(root, length):
        for _ in range(length):
            child = len(tree)+1
            tree.append((root,child))
            root = child
        return root
    arm(0,25)
    arm(0,1)
    arm(0,2)
    right = arm(0,connector)
    arm(right,37)
    arm(right,1)
    arm(right,1)
    return tree


def evaluate(tree, elementary):
    """Evaluate the CSF via Stanley's spanning-subgraph identity."""
    n = len(tree)+1
    power = [0]
    for k in range(1,n+1):
        value = (-1)**(k-1)*k*elementary.get(k,0)
        for j,e in elementary.items():
            if j<k:
                value += (-1)**(j-1)*e*power[k-j]
        power.append(value)
    children = [[] for _ in range(n)]
    for a,b in tree:
        children[a].append(b)
    def close(f):
        return sum(x*y for x,y in zip(power,f))
    def visit(v):
        f = [0,1]
        for w in children[v]:
            g = visit(w)
            h = [0]*(len(f)+len(g)-1)
            child_value=close(g)
            for i,x in enumerate(f):
                if x:
                    h[i] += x*child_value
                    for j,y in enumerate(g):
                        h[i+j] -= x*y
            f=h
        return f
    return close(visit(0))


def coefficient(tree, q, b):
    """Extract [e_b e_q^k] at degree n from (e_q=1,e_b=z), by exact interpolation."""
    n = len(tree)+1
    assert q!=b and b<=n and (n-b)%q==0
    values = [evaluate(tree,{q:1, b:z}) for z in range(n//b+1)]
    result = Fraction()
    for j in range(1,n//b+1):
        values = [t-s for s,t in zip(values,values[1:])]
        result += Fraction((-1)**(j-1)*values[0],j)
    assert result.denominator == 1
    return int(result)


def sample_general(q,A,B,random):
    tree=[]
    def child(v):
        w=len(tree)+1
        tree.append((v,w))
        return w
    def path(root,length):
        for _ in range(length):
            root=child(root)
        return root
    def end(root,j):
        ell=random.randrange(q*(j-1),q*j)
        order=random.randrange(q*j+1,q*(j+1)+1)
        path(root,ell)
        missing=order-1-ell
        while missing:
            size=random.randrange(1,min(q-1,missing)+1)
            twig=[child(root)]
            for _ in range(size-1):
                twig.append(child(random.choice(twig)))
            missing-=size
        return order
    u=end(0,A)
    # The as-yet-unbuilt right end may contain up to q(B+1) vertices.
    # Attach a short connector now, then extend one of its edges as needed.
    R=child(0)
    v=end(R,B)
    n=2*q*(A+B-1)+2+random.randrange(5)
    extra=n-u-v
    assert extra>=0
    if extra:
        # Keep the edge list directed away from 0 and in topological order.
        shifted=[(a+(a>=R)*extra,b+(b>=R)*extra) for a,b in tree if (a,b)!=(0,R)]
        return (shifted[:R-1]+[(0,R)]+[(j,j+1) for j in range(R,R+extra)]
                +shifted[R-1:])
    return tree


if __name__ == "__main__":
    tree = marked_tree()
    assert coefficient(tree,13,89) == -670464
    short=[coefficient(marked_tree(l),13,l+16) for l in range(1,38)]
    assert max(short)==-59748
    for l in range(38,161):
        tree=marked_tree(l)
        n=len(tree)+1
        assert coefficient(tree,13,n-52)==365040-7344*n
    print("Figure 1: [e_89 e_13^4] = -670464")
    print("All 37 smaller distances give a negative coefficient; maximum =", max(short))
    print("Affine formula independently checked for all 38 <= L <= 160.")
    rng=Random(2413)
    count=0
    for q in range(3,9):
        for A in (2,3,4):
            for B in (2,3,4):
                for _ in range(2):
                    t=sample_general(q,A,B,rng)
                    n=len(t)+1
                    k=A+B-1
                    expected=(q-1)**(k-2)*((1-q*k)*n+q*q*(k*k-1))
                    assert coefficient(t,q,n-q*k)==expected
                    count+=1
    print("General formula independently checked on",count,"trees with varied twigs.")
