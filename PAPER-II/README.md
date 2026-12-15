# Zero entries and empty bundles in fair lotteries with one surplus good

Version 1.0.0 — December 15, 2026

[Read the preprint](manuscript/manuscript.pdf) · [LaTeX](manuscript/manuscript.tex) · [Bibliography](manuscript/references.bib) · [Verification files](reproducibility/) · [Checksums](SHA256SUMS.txt)

Issued by Lemmarc, a research initiative. OpenAI Codex systems contributed to discovery, proofs, implementation, verification, independent AI review and writing. The preprint describes the human and AI contributions in “Contributions and AI use.” No external human peer review has been completed.

The manuscript contains all analytical proofs. The files below give optional exact checks. They require only standard Python 3.11 or later, tested on CPython 3.14.10. Use a fresh isolated copy, review the source and keep assertions enabled. Start in PAPER-II and use Bash.

~~~sh
set -eu
set -o pipefail
shasum -a 256 -c SHA256SUMS.txt
cd reproducibility
python3 -B -I -S check.py | cmp - certificate.txt
python3 -B -I -S sharp.py
python3 -B -I -S examples.py 4
python3 -B -I -S examples.py 100 --value 1/100
~~~

The four-agent matrix in Section 4 has rows (76,40,2,40,40), (38,14,24,24,14), (10,6,10,8,6), (1,0,1,0,0) in good order a,b,c,d,e. The first three double the rows in Aziz, Lu, Mackenzie and Suzuki, Appendix D, equation (D.1). The fourth row, extension and lottery are described in Section 4. The fair coin uses owner words 00212 and 10321 with agents numbered from zero.

The submask enumeration in check.py must reproduce certificate.txt byte for byte, including a welfare-increasing swap for each eligible allocation. The independent owner-word enumeration in sharp.py checks all bundle permutations. Both compare own utilities against all complete competitors regardless of fairness. Expect 1,024 allocations, 196 EF1, 138 integrally Pareto optimal and 27 satisfying both, none envy-freeable. Expect twice the mean own-minus-rival margins to have rows (0,0,74,154), (10,0,14,52), (2,0,0,14), (0,0,0,0). The last line of sharp.py is “all checks passed”.

For n at least four, examples.py prints both families in agent order. In the obstruction it appends one new good per added agent and checks expected comparisons and EF1 for the extended lottery. In the separate empty-bundle example the first n−2 goods have unit value, the final three have the selected positive rational value e for the last two agents only. The script evaluates the lower bound max(0,(n−2)(2−3e)/n−1) from Corollary 10. Expect zero for the first run and 4653/5000 for the second. This is an evaluation of the formula. The universal sharpness, global Pareto arguments for larger populations and optimization results rely on the proofs in the article.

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
