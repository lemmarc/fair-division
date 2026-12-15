# Fair and efficient lotteries for three agents and five indivisible goods

Version 1.0.0 — December 15, 2026

[Read the preprint](manuscript/manuscript.pdf) · [LaTeX](manuscript/manuscript.tex) · [Bibliography](manuscript/references.bib) · [Verification files](reproducibility/) · [Checksums](SHA256SUMS.txt)

Issued by Lemmarc, a research initiative. OpenAI Codex systems contributed to discovery, proofs, implementation, verification, independent AI review and writing. The preprint describes the human and AI contributions in “Contributions and AI use.” No external human peer review has been completed.

The mathematical specification is in the manuscript, especially Sections 3–6 and Appendix A. Theorem 1 is computer-assisted. Corollary 2 is analytical conditional on Theorem 1. No original research checkout, optimizer, prior table of orders or network access is needed to verify the theorem.

## Exact replay

Start in the PAPER-I directory. Review the source and use an isolated working copy. The commands below use Bash, gzip, shasum and a C++20 compiler (tested with Apple Clang 21 on arm64, 32-bit int, 64-bit signed counters and size type). The second verifier can also be used on its own with standard Python 3.11 or later, tested on CPython 3.14.10.

~~~sh
set -eu
set -o pipefail
shasum -a 256 -c SHA256SUMS.txt
cd reproducibility
gzip -dc forest.bin.gz | shasum -a 256
c++ -std=c++20 -O3 cones.cpp -o check
gzip -dc forest.bin.gz | ./check
python3 -B -I -S replay.py forest.bin.gz
~~~

The only proof data are forest.bin.gz. The 6,057,019 decompressed bytes hash to d0af39467c91fc5e16a2bde7c4869010282c7e0d6fb98cf329740fb21d891a87. Require exit status zero and the following totals.

~~~text
Verified all normalized orders. Rays 125, roots 2467, splits 503346, leaves 505813, supported occurrences 2016867, competitor checks 490098681.
Maximum depth 40, maximum support 11, maximum total mass 1029.
~~~

The Python reconstruction starts with 125 rays and 4,772 cells. Following its progress lines it must report 14,400 normalized triples, 2,467 trees, 503,346 branches, 505,813 leaves, depth 40, mass ceiling 1,029 and the following frequencies for support sizes 1 through 11.

~~~text
18081 71153 110002 131870 87042 58251 22097 6331 911 73 2
~~~

Its additional sum of leaf sizes includes overlaps. It is not a count of profiles. The implementations share the data format and geometric bound. They use different decompositions and different tests for possible gains. They trust local execution, libraries, compiler or interpreter and hardware. Neither uses the floating-point proposal process. The archive is for exact verification, not regeneration of search trajectories. No simulation data are required.

## Optional conditional proof in Lean

The exact checks above are independent of Lean. The formal files supply a separate conditional statement and dependency audit. From PAPER-I enter reproducibility/formal. Use Lean 4.36.0 as pinned by lean-toolchain with Lake and the bundled leanexport, leanchecker and lean4lean tools. Use Mathlib commit fc4f59e577feb1a4956671bc04ac18aaaf8cd842 with all transitive revisions recorded in lake-manifest.json. These external libraries and build products are not bundled. Inspect dependencies before execution. For offline replay, provision .lake/packages here with those nine checkouts and their compatible compiled imports. For example, set PACKAGES to the absolute path of a prepared Lake packages directory in an isolated environment, then run

~~~sh
mkdir -p .lake
ln -s "$PACKAGES" .lake/packages
python3 -B -I -S audit.py
~~~

Skip the link if the local packages already exist. The script builds Leaf and Challenge with warnings as errors, prints the definitions and checks six axiom reports. For leaf, directLeaf, forest, rankingForest, orbitForest and StatementCheck.conditional expect only propext, Classical.choice and Quot.sound. Both kernel replays must succeed. The combined export has 5,283 declarations on the pinned environment. The final line is “Passed standard kernel, independent Lean4Lean replay and axiom check.”

Challenge restates the conditional theorem with separate definitions of the model and conclusion while sharing the tree predicate. The ordered-field theorem assumes ranking invariance and a tree proof per orbit. In particular it does not certify the concrete geometry, binary input, traversal, numerical maxima or compiler. No end-to-end formal proof is claimed.

## Rebuilding the article

Start in this paper’s directory and enter the manuscript subdirectory as shown below. Only manuscript.tex and references.bib enter the build. Use Tectonic 0.17.0 with its XeTeX and BibTeX passes, a prepopulated bundle 33 cache (digest 6ffe055852f8faf66c0acbe1a7fb27f87b869a90bad1204f3bf4d9683f597c7c) and the same fonts. Set TECTONIC_CACHE_DIR if needed. The following compares the result on the original toolchain. Other TeX installations can change binary hashes.

~~~sh
set -eu
cd manuscript
here="$PWD"
work=$(mktemp -d)
cp manuscript.tex references.bib "$work/"
cd "$work"
export SOURCE_DATE_EPOCH=1797310800
tectonic --only-cached --untrusted --keep-logs --keep-intermediates manuscript.tex
cmp manuscript.pdf "$here/manuscript.pdf"
~~~

## Licensing

See [Licensing and attribution](LICENSING.md) for the separate software and research licenses, [machine evidence](notices/MACHINE-EVIDENCE.md) for exclusions and [embedded fonts](notices/README.md) for font notices.
