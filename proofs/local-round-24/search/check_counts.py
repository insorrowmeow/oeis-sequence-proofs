"""Independent count of all tree shapes by the dissymmetry formula."""
from math import comb
from pathlib import Path


def multisets(count, cardinality, size):
    table=[[0]*(size+1) for _ in range(cardinality+1)]
    table[0][0]=1
    for part,classes in enumerate(count):
        if part==0 or part>size or classes==0: continue
        for k in range(cardinality,0,-1):
            for m in range(1,min(k,size//part)+1):
                factor=comb(classes+m-1,m)
                for s in range(m*part,size+1):
                    table[k][s]+=factor*table[k-m][s-m*part]
    return sum(row[size] for row in table)


def modest_trees(degree,N):
    planted=[0]*(N+1)
    unrooted=[0]*(N+1)
    for s in range(1,N+1):
        planted[s]=multisets(planted,degree-1,s-1)
        vertex=multisets(planted,degree,s-1)
        ordered_edge=sum(planted[i]*planted[s-i] for i in range(1,s))
        symmetric_edge=planted[s//2] if s%2==0 else 0
        assert (ordered_edge-symmetric_edge)%2==0
        unrooted[s]=vertex-(ordered_edge-symmetric_edge)//2
    return unrooted


if __name__=="__main__":
    table=Path(__file__).with_name("counts.txt").read_text().splitlines()[1:]
    rows=[list(map(int,line.split())) for line in table]
    N=rows[-1][0]
    four,three=modest_trees(4,N),modest_trees(3,N)
    for n,all_trees,exact,bip,modular in rows:
        assert n<=N and (all_trees,exact)==(four[n],four[n]-three[n])
        assert 0<=modular<=bip<=exact<=all_trees
    print(f"Independent shape counts agree at every order {rows[0][0]} through {N}.")
