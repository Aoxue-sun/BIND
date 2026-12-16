PYTHON ?= python3
export PYTHONDONTWRITEBYTECODE := 1
export OPENBLAS_NUM_THREADS := 1
export OMP_NUM_THREADS := 1
export MKL_NUM_THREADS := 1
export VECLIB_MAXIMUM_THREADS := 1
export NUMEXPR_NUM_THREADS := 1
export PYTHONPATH := src:software:CODE
.PHONY: demo test reproduce-paper evaluate-real-kg reproduce-optimality verify

verify:
	"$(PYTHON)" scripts/verify.py

demo:
	mkdir -p out
	"$(PYTHON)" -m bind_eval.cli smoke --smoke-dir software/smoke --out out/demo.json

test: verify
	"$(PYTHON)" -m bind_public_diag self-check
	"$(PYTHON)" scripts/small_graphs.py

reproduce-paper: verify
	mkdir -p out/paper
	"$(PYTHON)" software/scripts/verify_core_tables_independent.py --out out/paper/R05.json
	"$(PYTHON)" scripts/paper_endpoints.py
	"$(PYTHON)" scripts/cases.py

evaluate-real-kg: verify
	"$(PYTHON)" scripts/verify.py --tables
	"$(PYTHON)" -m bind_eval.cli eval-real-kg --queries software/examples/REAL_KG_T2B/queries.csv --candidates software/examples/REAL_KG_T2B/candidates.csv --kg-pair FB15K-DB15K --tables-root "$(BIND_MMKB_TABLES)" --out-dir out/real
	cmp software/examples/REAL_KG_T2B/expected/per_query.csv out/real/per_query.csv
	cmp software/examples/REAL_KG_T2B/expected/summary.csv out/real/summary.csv

reproduce-optimality: verify
	"$(PYTHON)" scripts/paper_endpoints.py --optimality-only
	"$(PYTHON)" scripts/cases.py

.PHONY: verify-local-costs
verify-local-costs: verify
	"$(PYTHON)" scripts/verify.py --local-tables
	"$(PYTHON)" scripts/local_costs.py

.PHONY: reproduce-composition
reproduce-composition: verify
	"$(PYTHON)" scripts/composition.py
