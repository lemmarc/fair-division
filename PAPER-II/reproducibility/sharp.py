"""Three zeros can defeat the deterministic conclusion. Run python -B sharp.py.
Exhaustive, standalone integer verification of the sharpness witness and lottery.
Agents 0-3, goods a-e. A permutation p means agent i receives the old bundle p[i].
"""
from itertools import permutations, product

V = ((76, 40, 2, 40, 40), (38, 14, 24, 24, 14),
     (10, 6, 10, 8, 6), (1, 0, 1, 0, 0))
I = range(4)
G = range(5)
LOTTERY = ((0, 0, 2, 1, 2), (1, 0, 3, 2, 1))


def word(a):
    return ''.join(map(str, a))


def verify():
    assert __debug__
    assert all(len(row) == 5 and min(row) >= 0 for row in V)
    assert max(row.count(0) for row in V) == 3
    print('values', V)
    matching = (1, 2, 3, 0)
    assert len(set(matching)) == len(I)
    assert all(V[i][matching[i]] > 0 for i in I)
    print('positive injection, good per agent', matching)
    weights = {h: tuple(V[i][h[i]] for i in I) for h in permutations(G, 4)}
    W = max(map(sum, weights.values()))
    Wpos = max(sum(q) for q in weights.values() if min(q) > 0)
    assert Wpos < W
    print('maximum injection weight', W, 'positive-only maximum', Wpos)
    owners = list(product(I, repeat=len(G)))
    assert len(owners) == 1024
    bundle = {a: tuple(tuple(g for g in G if a[g] == j) for j in I) for a in owners}
    val = {a: tuple(tuple(sum(V[i][g] for g in b) for b in bundle[a]) for i in I)
           for a in owners}
    own = {a: tuple(val[a][i][i] for i in I) for a in owners}
    ef1 = {a for a in owners if all(
        own[a][i] >= val[a][i][j] or
        any(own[a][i] >= val[a][i][j] - V[i][g] for g in bundle[a][j])
        for i in I for j in I if i != j)}
    po = {a for a in owners if not any(
        all(y[i] >= own[a][i] for i in I) and any(y[i] > own[a][i] for i in I)
        for y in own.values())}
    F = ef1 & po
    print('complete', len(owners), 'EF1', len(ef1), 'integral PO', len(po), 'F', len(F))
    print('owners  own utilities  improving permutation  welfare before -> after')
    for a in sorted(F):
        old = sum(own[a])
        new, p = max((sum(val[a][i][p[i]] for i in I), p) for p in permutations(I))
        assert new > old
        print(word(a), own[a], word(p), old, '->', new)
    print('every F allocation admits a welfare-improving permutation')
    assert all(a in F for a in LOTTERY)
    print('equal-probability tickets', [word(a) for a in LOTTERY])
    print('own minus rival expected margins multiplied by', len(LOTTERY))
    for i in I:
        row = tuple(sum(own[a][i] - val[a][i][j] for a in LOTTERY) for j in I)
        print(row)
        assert min(row) >= 0
    print('all checks passed')


if __name__ == '__main__':
    verify()
