"""Rational finite-moment tests for eventual failure of Ehrhart real-rootedness."""
from fractions import Fraction
from math import comb, factorial


F = [0, 12, 134, 386, 393, 128]
THRESHOLD = 29492


def weight_test(coeffs,f):
    # coeffs[j] are the first monic coefficients in descending degree.
    assert coeffs[0]==1 and f[0]==0
    powers=[0]  # P_0 is unused because f has vanishing constant.
    for j in range(1,len(coeffs)):
        powers.append(-j*coeffs[j]-sum(coeffs[i]*powers[j-i] for i in range(1,j)))
    return sum(c*d*powers[i+j] for i,c in enumerate(f) for j,d in enumerate(f))


def binom(n,k):
    return comb(n,k) if 0<=k<=n else 0


def high(s,a,gap,k):
    assert a+s-k>s
    kappa=gap-s+1
    return sum(comb(s,t)*binom(a,k-s+e+i)*binom(a+gap,k+kappa-1+t-i)
               for e in (0,1) for t in range(e,s+1) for i in range(t-e+1))


def finite(s,a,gap,scale,f):
    leading=high(s,a,gap,0)
    assert leading==comb(a+gap+1,gap-s+1)
    ratio=Fraction(scale,a*a)
    coeffs=[Fraction(high(s,a,gap,k),leading)*ratio**k for k in range(2*len(f)-1)]
    return weight_test(coeffs,f)


def limiting(s,gap,scale,f):
    g=gap-s+1
    coeffs=[sum(Fraction(factorial(g)*scale**k,factorial(k-i)*factorial(g+k+i))
                for i in range(min(k,s-1)+1)) for k in range(2*len(f)-1)]
    return weight_test(coeffs,f)


def certificate(a):
    return -finite(3,a,31,500,F)*(a+32)**10*a**20


if __name__=='__main__':
    val=limiting(3,31,500,F)
    assert val==Fraction(-1054407978478990104362886153411475625,
                         296042917536185121833740747374020184)
    assert val<0
    row=[certificate(THRESHOLD+i) for i in range(32)]
    for j in range(31):
        assert row[0]>0,(j,row[0])
        row=[b-a for a,b in zip(row,row[1:])]
    assert row==[0]
    assert certificate(THRESHOLD-1)<0
    print('Limit negative. All 31 forward differences through degree 30 positive.')
    print(f'The degree-five square test is strictly negative for every a >= {THRESHOLD}.')
