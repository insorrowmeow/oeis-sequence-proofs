"""Non-real-root certificate from just 19 interior Ehrhart counts."""
from fractions import Fraction
from math import comb


def interior(j):
    total = 37+2*j
    def violation(c, minimum):
        return sum(comb(c+s-1,s)*comb(1164-c+total-s,total-s)
                   for s in range(minimum,total+1))
    return comb(1164+total,total)-violation(600,j+1)-violation(561,j+40)


def top_coefficients():
    return [sum((-1)**i*comb(1165,i)*interior(j-i) for i in range(j+1))
            for j in range(19)]


def square_obstruction(h):
    ell = h[0]
    scaled = [0]+[(-1)**i*h[i]*ell**(i-1) for i in range(1,19)]
    moment = [564]
    for k in range(1,19):
        moment.append(-k*scaled[k]-sum(scaled[j]*moment[k-j] for j in range(1,k)))
    square=[1]
    for z in (170,300,400,520,661):
        for _ in range(2):
            square=[a-z*ell*b for a,b in zip([0]+square,square+[0])]
    return sum(c*moment[8+i] for i,c in enumerate(square)), ell**18


if __name__=="__main__":
    coeffs=top_coefficients()
    numerator,denominator=square_obstruction(coeffs)
    assert denominator > 0
    assert -842*10**39*denominator < numerator < -841*10**39*denominator
    print("Exact bounds: -842 * 10^39 < sum of squares < -841 * 10^39")
    print("19 interior counts. Sum of squares =", float(Fraction(numerator,denominator)))
