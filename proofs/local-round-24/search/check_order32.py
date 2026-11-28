"""Check all six modular survivors of order 32 from explicit arm descriptions."""
from collections import Counter
from itertools import product
from math import prod


def branches(short_fork, long_fork):
    # Root at vertex 0. Each of the last two sides has total order 12 or 16.
    # On a forked side one vertex is moved from the tip to a new leaf.
    parent = [-1]
    for length, fork in ((1,0),(2,0),(12,short_fork),(16,long_fork)):
        tip = 0
        initial = len(parent)
        for _ in range(length-bool(fork)):
            parent.append(tip)
            tip = len(parent)-1
        if fork:
            parent.append(initial+fork-1)
    assert len(parent)==32
    return parent


def cut_profiles(parent):
    # Each state stores both the number of cuts and one actual cut mask.
    # Unlike the census this pass admits singleton blocks. Bits of the
    # mask refer to physical edges, one per non-root vertex.
    tables = [{(1,()):(1,0)} for _ in parent]
    for child in range(len(parent)-1,0,-1):
        par = parent[child]
        new = {}
        for ((a,A),(ways_a,ma)), ((b,B),(ways_b,mb)) in product(tables[par].items(),tables[child].items()):
            AB = A+B
            for state, extra in (((a+b,tuple(sorted(AB))),0),((a,tuple(sorted((*AB,b)))),1<<(child-1))):
                count,mask = new.get(state,(0,ma|mb|extra))
                new[state]=(count+ways_a*ways_b,mask)
        tables[par]=new
        tables[child]={}
    profiles={}
    for (a,A),(ways,ma) in tables[0].items():
        key=tuple(sorted((*A,a)))
        count,mask=profiles.get(key,(0,ma))
        profiles[key]=(count+ways,mask)
    assert sum(w for w,m in profiles.values())==2**31
    return profiles


def actual_sizes(mask,parent):
    # Independent verification of actual connected blocks in the supplied graph.
    component=[0]*len(parent)
    for child,par in enumerate(parent[1:],1):
        component[child] = child if mask>>(child-1)&1 else component[par]
    return tuple(sorted(Counter(component).values()))


def all_types(n,min_size=1):
    if n==0:
        yield ()
    for a in range(min_size,n+1):
        for rest in all_types(n-a,a):
            yield (a,*rest)


def main():
    partitions=set(all_types(32))
    assert len(partitions)==8349
    p=[3,0,-2]
    for k in range(3,33):
        p.append(p[k-3]-p[k-2])
    expected={(0,0):-65548,(5,0):-30821,(0,5):-23729,(5,5):-17899}
    for x,y in product((0,5,7),(0,5)):
        par=branches(x,y)
        counts=cut_profiles(par)
        for partition,(_,mask) in counts.items():
            assert actual_sizes(mask,par)==partition
        missing=partitions-counts.keys()
        # Stanley's exact power-sum expansion at e_2=e_3=1, others 0.
        value=sum((-1)**(32-len(parts))*ways*prod(p[s] for s in parts)
                  for parts,(ways,_) in counts.items())
        if x==7:
            assert (5,13,14) in missing
        else:
            assert not missing and value==expected[x,y]
        print(f"forks={(x,y)}, realized types={len(counts)}, evaluation={value}")


if __name__=="__main__":
    main()
