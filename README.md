# Randomized fair division of indivisible goods

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25255593.svg)](https://doi.org/10.5281/zenodo.25255593)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25256302.svg)](https://doi.org/10.5281/zenodo.25256302)

**Lemmarc · Repository version 1.0.1**

[Paper I](PAPER-I/manuscript/manuscript.pdf) · [Paper II](PAPER-II/manuscript/manuscript.pdf) · [Theorem map](THEOREMS.md)

[Reproduction](REPRODUCE.md) · [Verification](VERIFICATION.md) · [Prior work](PRIOR-ART.md) · [Contributions](AI-DISCLOSURE.md) · [Citation](CITATION.cff) · [Licensing](LICENSING.md) · [Checksums](PUBLIC-MANIFEST.sha256)

External human peer review has not yet occurred.

## Research scope

Can a lottery eliminate envy in expectation while every allocation it draws is fair up to one good and Pareto optimal? These two independent preprints study that question for additive valuations.

| Paper | Main result | Read and reproduce |
|---|---|---|
| I · [Fair and efficient lotteries for three agents and five indivisible goods](PAPER-I/manuscript/manuscript.pdf) | One rational lottery works for all valuations sharing the same three weak orders over bundles. | [Source](PAPER-I/manuscript/) · [Exact verification](PAPER-I/README.md) |
| II · [Zero entries and empty bundles in fair lotteries with one surplus good](PAPER-II/manuscript/manuscript.pdf) | At most two zeros per row suffice with at most one surplus good. With three zeros, some families force two empty bundles with probability approaching one as the population grows. | [Source](PAPER-II/manuscript/) · [Analytical proofs and example checks](PAPER-II/README.md) |

## Evidence and limitations

**Paper I** covers arbitrary nonnegative additive valuations for three agents and five goods, including ties. A finite comparison forest gives a computer-assisted proof. A C++ verifier and a separate Python implementation check the same data in different ways. The optional Lean development proves a conditional implication.

**Paper II** gives analytical proofs for variable population sizes. It separates failure of a deterministic subsidy condition from failure of a lottery. The examples exhibiting that failure still admit a fair lottery. The paper also studies two valuation types, costs of empty bundles and uniform access to designated goods.

### Using this repository

Each paper directory includes its own manuscript, bibliography, reproducibility files, checksums, citation record, licenses and notices. You can use either directory independently. Start with the [reproduction guide](REPRODUCE.md) or the [theorem map](THEOREMS.md).

[Limitations](LIMITATIONS.md)

## Citation and reuse

Cite **Lemmarc** as the issuing research initiative, followed by the individual preprint title, version and date. See [Paper I citation](PAPER-I/CITATION.cff) and [Paper II citation](PAPER-II/CITATION.cff). The [repository citation](CITATION.cff) describes the shared software collection. Both manuscripts and their standalone packages retain version 1.0.0. The repository correction changes presentation only.

## Publications

Lemmarc published these two independently citable preprints on December 15, 2026. Use the version DOI to cite the exact edition.

| Preprint | Version 1.0.0 DOI | Concept DOI (all versions) |
| --- | --- | --- |
| Paper I · Fair and efficient lotteries for three agents and five indivisible goods | [10.5281/zenodo.25255593](https://doi.org/10.5281/zenodo.25255593) | [10.5281/zenodo.25255592](https://doi.org/10.5281/zenodo.25255592) |
| Paper II · Zero entries and empty bundles in fair lotteries with one surplus good | [10.5281/zenodo.25256302](https://doi.org/10.5281/zenodo.25256302) | [10.5281/zenodo.25256301](https://doi.org/10.5281/zenodo.25256301) |
