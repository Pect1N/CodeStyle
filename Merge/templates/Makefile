# Минимальный шаблон команд проекта (Python + uv + ruff + mypy + pytest).
# Подстройте пути/маркеры под профиль проекта.

.PHONY: sync check lint format format-check type-check type-check-tests test test-integration coverage diff-check build clean

sync:
	uv sync --group dev

check: format-check lint type-check test diff-check

lint:
	uv run --locked ruff check .

format:
	uv run --locked ruff format .
	uv run --locked ruff check --fix .

format-check:
	uv run --locked ruff format --check .

type-check:
	uv run --locked mypy src

type-check-tests:
	uv run --locked mypy tests

test:
	uv run --locked pytest -q -m "not (integration or slow or gpu or hardware)"

test-integration:
	uv run --locked pytest -q -m "integration and not (gpu or hardware)"

coverage:
	uv run --locked pytest -q --cov -m "not (integration or slow or gpu or hardware)"

diff-check:
	git diff --check

build:
	uv lock --check
	uv build

clean:
	# Осторожно: удаляет только локальные кеши/артефакты сборки.
	rm -rf .pytest_cache .mypy_cache .ruff_cache .coverage htmlcov build dist
