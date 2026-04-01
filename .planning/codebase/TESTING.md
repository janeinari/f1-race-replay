# Testing

## Current state (what exists today)

- **No test framework is configured** at the repo level.
  - No `pytest.ini`, `tox.ini`, `noxfile.py`, `pyproject.toml`, or similar configs were found.
  - `requirements.txt` does **not** include `pytest`, `coverage`, `hypothesis`, etc.
- **No tests were found** in typical locations/patterns:
  - No `tests/` directory found.
  - No `test_*.py` / `*_test.py` / `*.spec.*` files found.
- **No CI workflows** were found under `.github/workflows/` to run tests automatically.

## How to run tests (if/when added)

Because there is no test runner currently wired up, there is no single canonical command in the repo today. A conventional setup for this repo would likely be:

- **Install dev dependencies** (would require adding them first):
  - `pytest`
  - optionally `pytest-cov` for coverage
- **Run unit tests**:
  - `python -m pytest`
- **Run with coverage**:
  - `python -m pytest --cov=src --cov-report=term-missing`

## Suggested test layout (conventional)

If tests are introduced, a typical layout that matches the current import style (`src.*`) would be:

- `tests/`
  - `test_f1_data.py`
  - `test_time.py`
  - `test_tyres.py`
  - `test_settings.py`

## High-value test targets (gaps)

Based on the code structure and responsibilities, the biggest current gaps are:

- **Pure functions / utilities (easy wins)**:
  - `src/lib/time.py`: parsing/formatting edge cases
  - `src/lib/tyres.py`: mapping correctness / unknown values
  - `src/lib/settings.py`: path selection and persistence behavior (mock filesystem/env)
- **Telemetry/data transforms**:
  - `src/f1_data.py`: frame generation and safety car simulation logic (would benefit from deterministic fixtures and small synthetic inputs)
- **UI smoke tests (harder, but valuable)**:
  - Arcade rendering/components in `src/ui_components.py`
  - PySide6 windows under `src/gui/`

## Coverage & quality gates

- **Coverage reporting**: not currently configured.
- **Quality gates** (lint/type/test): not currently configured or enforced in CI.

## Notable uncertainties

- Whether the project intends to adopt a particular testing philosophy/tooling (e.g., `pytest` vs `unittest`) is not specified in the repository today.

