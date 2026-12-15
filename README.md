# Randomized fair division of indivisible goods

**Lemmarc · MATH-002 · Version 1.0.0 · December 15, 2026**

Can a lottery eliminate envy in expectation while every allocation it draws is fair up to one good and Pareto optimal? These two independent preprints study that question for additive valuations.

**Preprints. External human peer review has not yet occurred.** OpenAI Codex systems contributed to mathematical discovery, proof development, implementation, verification, independent AI review and writing. [Contributions and human responsibility](AI-DISCLOSURE.md)

| Paper | Main result | Read and reproduce |
|---|---|---|
| I · [Fair and efficient lotteries for three agents and five indivisible goods](PAPER-I/manuscript/manuscript.pdf) | One rational lottery works for all valuations sharing the same three weak orders over bundles. | [Source](PAPER-I/manuscript/) · [Exact verification](PAPER-I/README.md) |
| II · [Zero entries and empty bundles in fair lotteries with one surplus good](PAPER-II/manuscript/manuscript.pdf) | At most two zeros per row suffice with at most one surplus good. With three zeros, some families force two empty bundles with probability approaching one as the population grows. | [Source](PAPER-II/manuscript/) · [Analytical proofs and example checks](PAPER-II/README.md) |

## How the papers differ

**Paper I** covers arbitrary nonnegative additive valuations for three agents and five goods, including ties. A finite comparison forest gives a computer-assisted proof. A C++ verifier and a separate Python implementation check the same data in different ways. The optional Lean development proves a conditional implication.

**Paper II** gives analytical proofs for variable population sizes. It separates failure of a deterministic subsidy condition from failure of a lottery. The examples exhibiting that failure still admit a fair lottery. The paper also studies two valuation types, costs of empty bundles and uniform access to designated goods.

## Using this repository

Each paper directory includes its own manuscript, bibliography, reproducibility files, checksums, citation record, licenses and notices. You can use either directory independently. Start with the [reproduction guide](REPRODUCE.md) or the [theorem map](THEOREMS.md).

[Verification](VERIFICATION.md) · [Limitations](LIMITATIONS.md) · [Prior work](PRIOR-ART.md) · [Licensing](LICENSING.md) · [Public manifest](PUBLIC-MANIFEST.sha256)

## Citation

Cite **Lemmarc** as the issuing research initiative, followed by the individual preprint title, version and date. See [Paper I citation](PAPER-I/CITATION.cff) and [Paper II citation](PAPER-II/CITATION.cff). The [repository citation](CITATION.cff) describes the shared software collection.
