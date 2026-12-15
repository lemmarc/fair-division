# Reproduction guide

Work from a clean copy. Check integrity before running any code. The repository manifest covers every supplied file except itself. For the complete tree, run this at the root.

~~~sh
shasum -a 256 -c PUBLIC-MANIFEST.sha256
~~~

For one paper alone, enter its directory and run `shasum -a 256 -c SHA256SUMS.txt`. Use unmodified file bytes. Review code before execution and run it in an isolated working directory.

| Starting directory | Procedure | What to expect |
|---|---|---|
| [PAPER-I](PAPER-I/README.md) | Follow the exact replay instructions using C++20 with gzip or standard Python 3.11+. | Each route checks the forest, including all 505,813 leaves. Run both for comparison. |
| [PAPER-I/reproducibility/formal](PAPER-I/reproducibility/formal/) | Follow the optional Lean section of [Paper I](PAPER-I/README.md). Provision pinned libraries separately. | Six axiom reports and two kernel checks for the conditional result. |
| [PAPER-II](PAPER-II/README.md) | Run the two Python enumerations and optional family generator with assertions enabled. | The 27 eligible allocations and the two tickets match Section 4. The general proofs are analytical. |

For either LaTeX build, start again in the paper directory. Its README enters `manuscript/` and copies only the TeX and bibliography into an empty directory. The byte comparison uses the documented Tectonic cache and epoch. Other typesetting environments can change PDF bytes. No compilation or software installation is required to read the papers.
