"""Test the one comparison proposed in Ma--Wang Remark 1 using exact cuts."""
import sys
from check_rows import approximate, certify_pair, fmpz_poly, insert


def verify(max_k):
    # Only the first five columns are needed. old[0] will be A_{k-2,0}.
    row = [fmpz_poly([1])]
    for n in range(1, max_k):
        old = row
        row = []
        for i in range(min(n,4)+1):
            keep = insert(old[i], 3*n-i-3) if i < len(old) else fmpz_poly([])
            drop = old[i-1] if i else fmpz_poly([])
            row.append(insert(keep+drop, 3*n-i-2))
        k = n+1
        if k < 5:
            continue
        big, small = old[0], insert(row[4], 3*k-7)
        assert big.degree() == small.degree()+1 == 2*k-5
        certify_pair(big, small, approximate(big), approximate(small))
        print(f"k={k}: Remark 1 comparison verified", flush=True)


if __name__ == "__main__":
    verify(int(sys.argv[1]))
