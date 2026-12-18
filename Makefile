.PHONY: help install lint format test live bench catalog verify
.DEFAULT_GOAL := help
SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c

help: ## show available commands
	@awk 'BEGIN {FS = ":.*## "}; /^[a-zA-Z_-]+:.*## / {printf "%-12s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## install the project and dev tools
	uv sync

lint: ## check style and formatting
	@! grep -oE 'https?://[^/"]+' uv.lock | grep -vxE 'https://(pypi\.org|files\.pythonhosted\.org)' || (echo "uv.lock points outside PyPI" && false)
	uv run ruff check overhead tests bench
	uv run ruff format --check overhead tests bench

format: ## apply formatting fixes
	uv run ruff check --fix overhead tests bench
	uv run ruff format overhead tests bench

test: ## offline tests
	uv run pytest

live: ## tests against the live Planetary Computer
	OVERHEAD_LIVE=1 uv run pytest tests/test_live.py

bench: ## time agents on bench/tasks.json, 4 runs each (about 16 sessions, $10); LABEL=...
	uv run python bench/run.py --repeat 4 --jobs 8 --label "$(LABEL)"

catalog: ## rebuild the catalog snapshot that ships in the package
	uv run python -c "from pathlib import Path; from overhead import catalog; catalog.refresh(None, out=Path('overhead/catalog.json'), log=print)"

verify: lint test ## run before handing over changes
