# BIND: A Benchmark for Query Reliability under Incomplete and Ambiguous Entity Alignment in Knowledge Graphs

**BIND v1.3.0** evaluates how uncertain entity alignments affect downstream answers. It includes 6,400 core queries, 2,541 separately frozen queries, candidate snapshots and per-query evidence for two MMKB graph pairs and the OpenEA extension.

Start with [the quick start](docs/QUICKSTART.md). See [the extended analysis guide](docs/EXTENSIONS.md) for additional results and their scope. Code and data have different licenses. Consult [NOTICE](NOTICE) and [the file register](LICENSE_REGISTER.csv) before reuse.

| Command | What you get |
|---|---|
| `make demo` | Eight synthetic queries with expected smoke outputs |
| `make test` | Public API and R22 regression tests plus 1,048 small matching problems checked against a rational oracle |
| `make reproduce-paper` | Frozen core tables, negative results and worked examples |
| `make evaluate-real-kg` | 80 real queries answered against hash-verified, user-supplied MMKB tables |
| `make reproduce-optimality` | Frozen 720-task cost statistics and exact re-solving of three small real components, including one formal R16 query |
| `make verify-local-costs` | Re-enumerate local bindings and exact gaps for all 720 tasks from verified MMKB inputs |
| make reproduce-composition | Recompute post-hoc sensitivity and the joint bootstrap from the bundled R12 tables |

* [Scientific coverage and limits](docs/EVIDENCE.md)
* [Data dictionary and file formats](docs/DATA_DICTIONARY.md)
* [Real-case tutorial](docs/REAL_CASES.md)
* [Licenses and attributions](NOTICE)
* [Measured running costs](docs/RUNNING_COST.md)
* [Maintenance and release procedure](docs/MAINTENANCE.md)

Aoxue Sun · College of Information Science and Engineering, Northeastern University, Shenyang, China · 1910680@stu.neu.edu.cn · ORCID 0009-0003-9376-4017.

The legacy `bind_eval.cli eval-real-kg` outputs method-specific predictions and answer summaries. The diagnostic CLI `bind_public_diag diagnose` uses SameAs reference links to enumerate reachable answers and label B1 errors; `aggregate` computes rates for a chosen population. For both working examples see [the real-MMKB quick start](docs/QUICKSTART.md#diagnose-reachability-and-b1-errors-on-80-real-mmkb-queries).

R30 incorporates the R29 PATCH01 diagnostic interface and the accepted R22 results. The verified DEV example produces 320 diagnostic rows and 77 unique-reference S0 cases.

In diagnostic summaries, `n_ABSTAIN` counts B3 decisions. B1 uses the S0 A/B/C/D decomposition. A query can contribute to both its B1 class and the B3 abstention count.

### Reproducing the frozen C1 candidate graphs

For the reported paper results, read the two shipped files in `data/candidates/` and verify them from the resource root:

```sh
shasum -a 256 -c SHA256SUMS.txt
```

| Frozen gzip file | SHA-256 |
|---|---|
| `FB15K_DB15K_candidates.csv.gz` | `73e42a07b68a1fc353a6636290a89a2b5fde983757f54874a11ed5a50982ebd7` |
| `FB15K_YAGO15K_candidates.csv.gz` | `feb67a9adba4d1621133311bccef55c5c9cfcb43a70fae890d4f188c3d5956e4` |

The frozen export retains up to 20 forward and 10 reverse rows. For the paper's K=10 graph, keep positive-score edges at ranks 1–10 in each direction, take their union, and use the maximum recorded score per source–target pair. This gives 32,999 FB–DB edges and 48,525 FB–YAGO edges.

Rebuilding C1 from MMKB facts also reconstructs its structural candidate pool. The historical code uses mutual top-three neighbors within a degree bin. It adds a column-index offset before NumPy partitioning. For a fixed target this offset is constant across sources, so equal distances at the reverse cutoff can select different source IDs. NumPy partition behavior and floating-point distance calculations can vary across builds and BLAS backends even with a single thread. To compare a rebuild, check directed membership, rank and score, then compare the deduplicated K=10 graph. An explicit entity-ID tie rule defines a separate reconstruction mode for review. The published evaluation uses the archived snapshots above.
