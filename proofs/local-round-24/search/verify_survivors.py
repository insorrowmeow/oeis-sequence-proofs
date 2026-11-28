"""Exact tests for a parenthesized tree printed by CentroidSearch."""
from argparse import ArgumentParser
from collections import Counter
from functools import cache
from fractions import Fraction
from itertools import product
from math import prod
from pathlib import Path
import json


def parse(text):
    stack = []
    root = None
    for c in text.strip():
        if root is not None:
            raise ValueError(text)
        if c == "(":
            stack.append([])
        elif c == ")" and stack:
            tree = tuple(stack.pop())
            if stack:
                stack[-1].append(tree)
            else:
                root=tree
        else:
            raise ValueError(text)
    if stack or root is None:
        raise ValueError(text)
    return root


@cache
def size(t):
    return 1 + sum(map(size, t))


def coefficient(t):
    """[e_3 e_2^((n-3)/2)] from the bipartition formula."""
    n = size(t)
    assert n % 2 == 1
    b = weight = 0

    def visit(root, depth):
        nonlocal b, weight
        odd = depth % 2
        b += odd
        if (n - size(root)) % 2 == 0 and all(size(c) % 2 == 0 for c in root):
            degree = len(root) + (depth != 0)
            weight += (-1)**odd * 2**degree
        for c in root:
            visit(c, depth + 1)
    visit(t, 0)
    return (-1)**(n//2 + b) * (2*b - n + weight)


def cut_states(t, width):
    """Pairs (open root size, multiset of closed sizes >=2 in base 2**width)."""
    states = {(1,0)}
    for child in t:
        new = set()
        branch = small_states(child,width) if size(child)<=13 else cut_states(child,width)
        for (a, completed), (b, other) in product(states, branch):
            merged = completed + other
            new.add((a+b, merged))
            if b>=2:
                new.add((a, merged + (1 << (width*(b-2)))))
        states = new
    return states


small_states = cache(cut_states)


def partitions(n, minimum=1):
    if n == 0:
        yield ()
    for first in range(minimum, n + 1):
        for rest in partitions(n - first, first):
            yield (first, *rest)


def missing(t):
    n = size(t)
    width = n.bit_length()
    realized = {parts+(1<<(width*(root-2))) for root,parts in cut_states(t,width) if root>=2}
    # Singletons can be split off the non-singleton block into which they were
    # merged, by deleting one leaf at a time. The all-singletons partition is automatic.
    return next((p for p in partitions(n,2) if sum(1<<(width*(a-2)) for a in p) not in realized), None)


@cache
def specialization(elementary):
    # Characteristic polynomial of a formal alphabet with the given elementary
    # symmetric functions. Power sums up to degree d-1 give the trace map.
    d = len(elementary)
    recurrence = [(-1)**(j+1) * elementary[j-1] for j in range(1,d+1)]
    powers = [d]
    for k in range(1,d):
        powers.append(sum(recurrence[j-1] * powers[k-j] for j in range(1,k))
                      + k * recurrence[k-1])

    def reduced(p):
        while len(p) > d:
            leading = p.pop()
            for j, factor in enumerate(recurrence, 1):
                p[-j] += factor * leading
        return tuple(p + [0] * (d-len(p)))

    def mult(a,b):
        p = [0]*(2*d-1)
        for i,x in enumerate(a):
            for j,y in enumerate(b):
                p[i+j] += x*y
        return reduced(p)

    @cache
    def root_value(tree):
        f = reduced([0,1])
        for child in tree:
            g, total = root_value(child)
            comp = (total-g[0], *(-x for x in g[1:]))
            f = mult(f,comp)
        return f, sum(x*y for x,y in zip(f,powers))
    return root_value


def evaluate(t, elementary):
    return specialization(elementary)(t)[1]


def audit(t, check_cpet):
    # The source's (1,1/2,1/4) specialization is made integral by scaling.
    result = {"n":size(t)}
    if result["n"]%2:
        result["e32"] = coefficient(t)
    if check_cpet or result.get("e32",0)>=0:
        absent = missing(t)
        result["missing"] = absent
    if result.get("e32",0)<0 or result.get("missing"):
        return result
    for alphabet in ((0,4,4,4),(0,1,1),(0,0,1),(0,1,2,3),(0,1,2,0,1),
                     *product((0,),range(3),range(3),range(1,4))):
        val = evaluate(t, alphabet)
        if val < 0:
            result["evaluation"] = {"elementary":alphabet,"value":val}
            break
    return result


def interpolated_coefficient(t):
    """Independent coefficient test from exact integer specializations."""
    n=size(t)
    assert n%2 and n>=3
    # As a polynomial in the elementary coordinates (0,1,s), X_T/s
    # has degree at most (floor(n/3)-1)//2 in s^2.
    samples=range(1,(n//3-1)//2+2)
    return sum(Fraction(evaluate(t,(0,1,i)),i) *
               prod(Fraction(j*j,j*j-i*i) for j in samples if j!=i)
               for i in samples)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("files",nargs="+",type=Path)
    parser.add_argument("--all-types",action="store_true",
                        help="also test every connected partition on all survivors")
    parser.add_argument("--certificates",type=Path)
    parser.add_argument("--replay",action="store_true",help="read and verify JSONL records directly")
    parser.add_argument("--expect",type=Path,help="require the very same trees and certificates as a reference JSONL file")
    parser.add_argument("--independent-signs",action="store_true",help="check every odd-order coefficient by integer interpolation")
    parser.add_argument("--fixed-pair",action="store_true",help="require one of two fixed evaluations to be negative for every CPET tree")
    args = parser.parse_args()
    stats = Counter()
    pair_counts = Counter()
    records = []
    for f in args.files:
        for line in f.read_text().splitlines():
            old=json.loads(line) if args.replay else None
            text=old["tree"] if args.replay else line
            tree=parse(text)
            record = audit(tree,args.all_types or args.replay or args.fixed_pair or args.expect is not None)
            if args.fixed_pair and record["missing"] is None:
                first = evaluate(tree,(0,2,1,2)) < 0
                second = evaluate(tree,(0,0,2,1)) < 0
                if not (first or second):
                    raise ValueError(f"Both fixed evaluations are nonnegative for {text}")
                pair_counts[first,second] += 1
            if args.independent_signs and "e32" in record:
                if record["e32"]!=interpolated_coefficient(tree):
                    raise ValueError(f"Independent sign check failed for {text}")
            record["tree"] = text
            if old is not None and json.loads(json.dumps(record)) != old:
                raise ValueError(f"Certificate mismatch for {text}")
            reason = ("e32" if record.get("e32",0)<0 else "missing" if record.get("missing")
                      else "evaluation" if "evaluation" in record else "unresolved")
            stats[record["n"],reason]+=1
            records.append(record)
    if args.certificates:
        args.certificates.write_text("".join(json.dumps(row)+"\n" for row in records),encoding="utf-8")
    if args.expect:
        values=[json.loads(line) for line in args.expect.read_text().splitlines()]
        order=lambda x:(x["n"],x["tree"])
        if sorted(json.loads(json.dumps(records)),key=order)!=sorted(values,key=order):
            raise ValueError("The enumeration differs from the reference certificates.")
    for k,v in sorted(stats.items()): print(*k,v)
    if args.fixed_pair:
        print("Fixed evaluations, first only / both / second only:",
              pair_counts[True,False],pair_counts[True,True],pair_counts[False,True])
    print("CPET (when tested) and e32 >= 0:",sum(r.get("missing",1) is None and r.get("e32",-1)>=0 for r in records))
    if any(kind=="unresolved" for _,kind in stats):
        raise SystemExit("Unresolved candidates remain.")
