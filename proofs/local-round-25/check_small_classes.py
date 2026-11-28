from math import comb
from fractions import Fraction
from verify_counts import hstar as numerator


def binom(n,k):
    return comb(n,k) if 0<=k<=n else 0


def jac(p,q,j):
    return binom(p,j)*binom(q,j)


def explicit(classes):
    a,b = classes[-2:]
    if classes[:-2] == (1,):
        return [jac(a+1,b+1,j)-int(j==1) for j in range(a+2)]
    result=[jac(a+2,b+2,j)-jac(a+1,b+1,j-1) for j in range(a+3)]
    if classes[:-2] == (2,):
        result[1]-=3
        result[2]-=a+b
    else:
        result[1]-=2
    while not result[-1]:result.pop()
    return result


def beta(j,m):
    return Fraction(1,(m+j+1)*comb(m+j,j))


if __name__=='__main__':
    total=0
    for a in range(1,12):
        for b in range(a,17):
            for s in ((1,),(2,),(1,1)):
                if s==(2,) and a==1:continue
                classes=(*s,a,b)
                assert numerator(classes)==explicit(classes),classes
                total+=1
    for v in range(8,600):
        W=v-7
        integral=9*beta(1,W)-6*(v-1)*beta(2,W)+(v-1)**2*beta(3,W)
        assert integral==Fraction(3*(v*v-9*v+26),(v-6)*(v-5)*(v-4)*(v-3))
        assert 0<v*(v+2)*integral<48
    print(f'All {total} lattice-numerator identities and 592 quadrature bounds verified.')
