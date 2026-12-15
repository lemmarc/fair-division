# Verification and evidence

## Scope

Paper I combines an exact computational certificate with a conditional Lean result. Paper II gives analytical proofs and optional example checks.

External human peer review has not yet occurred.

## Paper I

[Direct checker](PAPER-I/reproducibility/cones.cpp) · [Independent reconstruction](PAPER-I/reproducibility/replay.py) · [Certificate](PAPER-I/reproducibility/forest.bin.gz)

The direct checker verifies comparison cones and exact gains. The independent reconstruction works through 4,772 sorted weak orders. Both cover 14,400 normalized ranking triples. They share the certificate and the geometric bound. The decompressed certificate contains 6,057,019 bytes with SHA-256 `d0af39467c91fc5e16a2bde7c4869010282c7e0d6fb98cf329740fb21d891a87`.

| Quantity | Verified value |
|---|---:|
| Roots | 2,467 |
| Branches | 503,346 |
| Leaves | 505,813 |
| Supported occurrences | 2,016,867 |
| Occurrence–competitor pairs | 490,098,681 |
| Maximum depth | 40 |
| Maximum support | 11 |
| Maximum total mass | 1,029 |

The optional [Lean result](PAPER-I/reproducibility/formal/Leaf.lean) assumes score invariance and a certified tree for each ranking orbit. The [statement check](PAPER-I/reproducibility/formal/Challenge.lean) independently defines the lottery conclusion but shares the tree predicate. The standard kernel and Lean4Lean accepted the combined export of 5,283 declarations on the pinned setup. The six audited targets use only propext, Classical.choice and Quot.sound. Concrete forest validation remains external to Lean.

## Paper II

[Submask enumeration](PAPER-II/reproducibility/check.py) · [Owner-word enumeration](PAPER-II/reproducibility/sharp.py) · [Certificate](PAPER-II/reproducibility/certificate.txt)

Of 1,024 complete allocations of the four-agent example, 196 satisfy EF1 and 138 are integrally Pareto optimal. Each of the 27 satisfying both admits a welfare-improving bundle permutation. The two equal-probability tickets pass the expected comparisons. The [generator](PAPER-II/reproducibility/examples.py) evaluates specific instances. The proof for arbitrary populations is in the manuscript.

These are computational and internal AI-assisted checks.
