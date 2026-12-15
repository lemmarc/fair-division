"""Independent integer replay of the four-agent example, 2026-12-15. No project imports."""

GOODS = "abcde"
ROWS = (
    (76, 40, 2, 40, 40),
    (38, 14, 24, 24, 14),
    (10, 6, 10, 8, 6),
    (1, 0, 1, 0, 0),
)
AGENTS = range(4)
ALL = (1 << len(GOODS)) - 1
EXPECTED = ((0, 0, 74, 154), (10, 0, 14, 52), (2, 0, 0, 14), (0, 0, 0, 0))


def check(condition, where):
    if not condition:
        raise ValueError(where)


def partitions(rest, seats):
    """Choose each next bundle from all submasks, including the empty one."""
    if seats == 1:
        yield (rest,)
        return
    bundle = rest
    while True:
        for tail in partitions(rest ^ bundle, seats - 1):
            yield (bundle,) + tail
        if not bundle:
            return
        bundle = (bundle - 1) & rest


def label(mask):
    return "".join(g for k, g in enumerate(GOODS) if (1 << k) & mask) or "-"


def value(i, mask):
    return sum(v for k, v in enumerate(ROWS[i]) if (1 << k) & mask)


def ef1(a, own):
    for i in AGENTS:
        for rival in a:
            if own[i] < value(i, rival):
                if not any(own[i] >= value(i, rival ^ bit)
                           for bit in (1, 2, 4, 8, 16) if rival & bit):
                    return False
    return True


def dominates(other, own):
    return other != own and all(other[i] >= own[i] for i in AGENTS)


def swap(a, own):
    for i in AGENTS:
        for j in range(i + 1, 4):
            gain = value(i, a[j]) + value(j, a[i]) - own[i] - own[j]
            if gain > 0:
                return i, j, gain
    raise ValueError(("No improving swap", a))


def main():
    check(all(len(r) == 5 and min(r) >= 0 and r.count(0) <= 3 for r in ROWS),
          "Profile")
    matching = "bcda"
    matched = tuple(ROWS[i][GOODS.index(matching[i])] for i in AGENTS)
    check(len(set(matching)) == 4 and min(matched) > 0, "Injection")
    print("Positive injection", matching, matched)

    utilities = {}
    for a in partitions(ALL, 4):
        check(all(sum(bool(b & (1 << k)) for b in a) == 1 for k in range(5)),
              ("Invalid partition", a))
        utilities[a] = tuple(value(i, a[i]) for i in AGENTS)
    check(len(utilities) == 4 ** 5, "Incomplete enumeration")
    fair = {a for a, own in utilities.items() if ef1(a, own)}
    efficient = {a for a, own in utilities.items()
                 if not any(dominates(u, own) for u in utilities.values())}
    family = {tuple(map(label, a)): a for a in fair & efficient}
    print("All, EF1, integral PO, both", len(utilities), len(fair),
          len(efficient), len(family))
    print("All members of F in agent order (- means empty) | swap | welfare gain")
    for names, a in sorted(family.items()):
        i, j, gain = swap(a, utilities[a])
        print(",".join(names), "|", i, j, "|", gain)

    total = [[0] * 4 for _ in AGENTS]
    for names in (("ab", "d", "ce", "-"), ("b", "ae", "d", "c")):
        a = family[names]  # Membership checks complete allocation, EF1 and PO.
        own = utilities[a]
        for i in AGENTS:
            for j in AGENTS:
                margin = own[i] - value(i, a[j])
                total[i][j] += margin
                if margin < 0:
                    # Check the stated deletions independently of the EF1 search.
                    remove = {"ab": "a", "ae": "a", "ce": "c"}.get(names[j], names[j])
                    check(margin + ROWS[i][GOODS.index(remove)] >= 0,
                          ("Deletion", names, i, j))
        print("Probability 1/2", ",".join(names), "own utilities", own)
    check(tuple(map(tuple, total)) == EXPECTED, "Margin matrix")
    check(all(min(row) >= 0 for row in total), "Ex-ante envy")
    print("Twice expected margins")
    for row in total:
        print(*row)


if __name__ == "__main__":
    main()
