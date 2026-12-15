# Theorem map

All goods have an owner. Empty bundles are allowed. With nonnegative additive values, a fair lottery gives each observer at least as much expected utility from their own bundle as from any rival's. Every supported allocation must satisfy EF1 (envy disappears after at most one deletion from the rival's bundle) and integral Pareto optimality against **all** complete integral allocations.

## [Paper I](PAPER-I/manuscript/manuscript.pdf)

| Result | Scope |
|---|---|
| Theorem 1 | Three agents, five goods. For each realizable triple of weak orders on all bundles, a common lottery uses at most 11 allocations and integer weights of total at most 1,029. These are construction bounds. |
| Corollary 2 | Padding and projection extend the conclusion down to zero goods. A three-agent counterexample would require at least six goods. |
| Lemmas 3–6 | Ranking refinement covers ties. Integer generators test expectations, strict signs recover feasibility, and each competitor is tested across the same product of row regions. |

The [verification guide](PAPER-I/README.md) identifies the proof data and the boundary of the optional formal argument.

## [Paper II](PAPER-II/manuscript/manuscript.pdf)

Here n is the number of agents and m the number of goods.

| Result | Scope |
|---|---|
| Theorem 1 | For m ≤ n+1, exclude n−m+2 agents who all value the same three goods at zero. This suffices at every positive row scaling. At most two zeros per agent suffice. At m=n+1 and n≥4, three zeros can defeat the deterministic subsidy condition despite positive coverage. The examples admit two-outcome fair lotteries. |
| Lemmas 2–4 and Theorem 5 | The finite-menu and payment arguments lead to matching constructions. With two unused goods the theorem requires an unmatched agent and a positive valuer among unmatched agents for each matched good. |
| Theorem 6 | With at most two types up to positive scaling, assume m ≤ n+1 or that no positive matching covers all agents. At most two outcomes up to within-type permutations and at most 2(n−1) labeled outcomes suffice. |
| Theorem 7 and Corollary 8 | In the stated common-good and additional-good model, a coupling bounds empty counts. Equal common values across the two rows permit the exact subset law. A polynomial-size program gives the minimum expected nondecreasing cost. |
| Theorem 9 and Corollary 10 | Fixed population parameters give separate sharp suprema for mean and tail costs. At m=n+1 with at most three zeros per row, EF1 permits at most two empty bundles. The near-certainty construction varies n. |
| Theorem 11 and Lemma 12 | For 2 ≤ k ≤ n, each of n−k designated goods must strictly dominate all three remaining goods together for every agent. The missing set is a uniform k-subset. Designated recipients may also receive other goods. |

See [Paper II's finite example checks](PAPER-II/README.md) and the full assumptions in the manuscripts.
