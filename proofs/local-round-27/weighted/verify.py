"""Verify the order-13 obstruction and minimality with Python integers only."""
import json
from itertools import combinations
from pathlib import Path

def insert(length, poly):
    # D_length(x^d) = (d+1)x^d + (length-d)x^(d+1)
    result=[0]*(len(poly)+1)
    for d, coeff in enumerate(poly):
        result[d]+=(d+1)*coeff
        result[d+1]+=(length-d)*coeff
    if result[-1]==0:
        result.pop()
    return result

def descent(k, deleted):
    length=0
    poly=[1]
    for j in range(1,k+1):
        if j not in deleted:
            poly=insert(length,poly)
            length+=1
        poly=insert(length,poly)
        length+=2
    return poly

def derivative(p):
    return [j*p[j] for j in range(1,len(p))]

def scaled_value(p,a,b=1):
    """b^deg(p) p(a/b), with positive denominator b."""
    assert b>0
    value,power=0,1
    for c in reversed(p):
        value=value*a+c*power
        power*=b
    return value

def obstruction():
    f=descent(13,set(range(1,8)))
    g=descent(13,set(range(7,14)))
    assert len(f)==len(g)==19
    h=[a+149*b for a,b in zip(f,g)]
    p=h
    values=[]
    for _ in range(3):
        values.append(scaled_value(p,-8))
        p=derivative(p)
    a,b,c=values
    assert b*b-a*c==-11708857328539864475919113666691197842481363928699433742700
    print('Order 13: H(-8), H\'(-8), H\'\'(-8) =', values)
    print('Laguerre expression =',b*b-a*c)

def subfamily():
    sets=[tuple(range(1,9)), *combinations(range(6,17),8)]
    assert len(sets)==len(set(sets))==166
    members=[descent(16,set(s)) for s in sets]
    assert all(len(p)==24 for p in members)
    h=list(map(sum,zip(*members)))
    a,b,c=[scaled_value(p,-34,5) for p in (h,derivative(h),derivative(derivative(h)))]
    laguerre=b*b-a*c
    assert laguerre==-2260909626961223670904852587285695629872674350755330374065706605185972003123107077661598570377819649750000
    print('Order 16: 5^44 times the Laguerre expression at -34/5 =',laguerre)

def four_deletions():
    f=descent(31,{1,2,3,4})
    g=descent(31,{28,29,30,31})
    assert len(f)==len(g)==58
    h=[a+1400*b for a,b in zip(f,g)]
    a,b,c=[scaled_value(p,-33) for p in (h,derivative(h),derivative(derivative(h)))]
    laguerre=b*b-a*c
    assert -3*10**298<laguerre< -2*10**298
    print('Order 31, four deletions: Laguerre expression at -33 =',laguerre)

def three_retained():
    f=descent(28,set(range(1,26)))
    g=descent(28,set(range(4,29)))
    assert len(f)==len(g)==31
    h=[a+270*b for a,b in zip(f,g)]
    a,b,c=[scaled_value(p,-22,3) for p in (h,derivative(h),derivative(derivative(h)))]
    laguerre=b*b-a*c
    assert -3*10**139<laguerre< -2*10**139
    print('Order 28, three retained: 3^58 times the Laguerre expression at -22/3 =',laguerre)

def minimality():
    mesh=json.loads(Path(__file__).with_name('mesh.json').read_text())
    count=0
    rank_count=0
    for k in range(1,13):
        for i in range(k+1):
            pts=mesh[f'{k},{i}']
            assert all(a<0 and b>0 for a,b in pts)
            assert all(a*d<c*b for (a,b),(c,d) in zip(pts,pts[1:]))
            for s in combinations(range(1,k+1),i):
                p=descent(k,set(s))
                degree=len(p)-1
                assert degree==2*k-i-1
                assert len(pts)==max(degree-1,0)
                assert p[-1]>0 and p[0]>0
                for j,(a,b) in enumerate(pts):
                    assert (-1)**(degree-1-j)*scaled_value(p,a,b)>0
                count+=1
            rank_count+=1
    print(f'Checked {count} fixed-set polynomials in {rank_count} (k,i) families for 1 <= k <= 12.')

def edge_minimality():
    mesh=json.loads(Path(__file__).with_name('edge-mesh.json').read_text())
    cases=0
    for label,orders in [('deleted4',range(4,31)),('retained3',range(3,28))]:
        for k in orders:
            i=4 if label=='deleted4' else k-3
            pts=mesh[f'{label},{k}']
            assert all(a<0 and b>0 for a,b in pts)
            assert all(a*d<c*b for (a,b),(c,d) in zip(pts,pts[1:]))
            for s in [range(1,i+1),range(k-i+1,k+1)]:
                p=descent(k,set(s))
                degree=len(p)-1
                assert degree==2*k-i-1 and p[0]>0 and p[-1]>0
                assert len(pts)==max(degree-1,0)
                for j,(a,b) in enumerate(pts):
                    assert (-1)**(degree-1-j)*scaled_value(p,a,b)>0
            cases+=1
    print(f'Checked common strict separators for both extremes in {cases} edge families.')

if __name__=='__main__':
    obstruction()
    subfamily()
    four_deletions()
    three_retained()
    minimality()
    edge_minimality()
