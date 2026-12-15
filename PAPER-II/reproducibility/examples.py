"""Generate exact instances for the two sharpness results. Python 3.11+."""
import argparse
from fractions import Fraction as Q


def obstruction(n):
    base = [(76,40,2,40,40), (38,14,24,24,14), (10,6,10,8,6), (1,0,1,0,0)]
    extra = n - 4
    rows = [row + (Q(1,4),)*extra for row in base]
    rows += [(1,0,1,0,0) + (1000*n,)*extra]*extra
    owners = [word + tuple(range(4,n)) for word in [(0,0,2,1,2), (1,0,3,2,1)]]
    return rows, owners


def occupancy(n, e):
    q = n - 2
    common = (1,)*q
    rows = [common + (0,)*3]*q + [common + (e,)*3]*2
    # X in {0,1,2}, E X >= q(2-3e)/n, hence Pr(X=2) >= E X - 1.
    return rows, max(Q(0), q*(2-3*e)/n - 1)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('n', type=int)
    parser.add_argument('--value', type=Q, default=Q(1,100))
    args = parser.parse_args()
    n = args.n
    if n < 4 or args.value <= 0:
        parser.error('require n >= 4 and a positive rational value')
    rows, words = obstruction(n)
    for tag, profile in [('Obstruction', rows), ('Occupancy', occupancy(n,args.value)[0])]:
        print(tag)
        for i, row in enumerate(profile):
            assert len(row) == n+1 and row.count(0) <= 3
            print(i, *row)
    print('Equal-probability owner lists for obstruction', words)
    for i,row in enumerate(rows):
        totals = [0]*n
        for word in words:
            for g,owner in enumerate(word):
                totals[owner] += row[g]
            own = sum(row[g] for g in range(n+1) if word[g]==i)
            for j in range(n):
                rival = [row[g] for g in range(n+1) if word[g]==j]
                assert own >= sum(rival) - max(rival,default=0)
        assert totals[i] == max(totals)
    print('Obstruction lottery passes EF1 and expected comparisons')
    print('Occupancy lower bound on probability of two empty bundles', occupancy(n,args.value)[1])


if __name__ == '__main__':
    main()
