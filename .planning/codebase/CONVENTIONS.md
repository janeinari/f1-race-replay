# Codebase Conventions

## Language & runtime

- **Primary language**: Python
- **Supported runtime**: Python **3.11+** (per `README.md`)
- **Entry point**: `main.py`
- **Main package/layout**: `src/` is used as an import root (e.g., `from src.f1_data import ...`)

## Repository layout (high level)

- **App entry / CLI dispatch**: `main.py`
  - Supports GUI by default; CLI mode via `--cli`
  - Viewer mode via `--viewer` and flags like `--year`, `--round`, `--qualifying`, `--sprint`, `--refresh-data`
- **Core telemetry / session loading**: `src/f1_data.py`
- **UI**:
  - `src/ui_components.py` (Arcade UI components)
  - `src/gui/` (PySide6 GUI)
  - `src/interfaces/` (qualifying and race replay interfaces)
- **Shared utilities**: `src/lib/` (e.g., `settings.py`, `time.py`, `tyres.py`)
- **Generated/runtime data** (ignored by git): `.fastf1-cache/`, `computed_data/` (see `.gitignore` and `README.md`)

## Dependencies & environment management

- **Dependencies are managed via**: `requirements.txt` (no `pyproject.toml` / Poetry / uv config found).
- **Install**:
  - `pip install -r requirements.txt` (per `README.md`)
- **FastF1 cache**:
  - Default cache folder: `.fastf1-cache` (also configurable via `src/lib/settings.py`).

## Formatting, linting, type-checking (current state)

No repository-level configuration files for automated style checks were found:

- **No formatter config**: no `pyproject.toml`, `black` config, `isort` config, or `.editorconfig` found.
- **No linter config**: no `ruff.toml`, `.flake8`, `pylintrc`, or `eslint` config found.
- **No type-checker config**: no `mypy.ini`, `pyrightconfig.json`, or `py.typed` package markers found.

### What the code currently does

- **Type hints are used selectively**:
  - Some modules use `typing` + annotations (e.g., `src/lib/settings.py`, `src/bayesian_tyre_model.py`).
  - Other modules use minimal annotations and looser style.
- **Docstrings/comments**: present in some modules for intent/behavior; not consistent everywhere.
- **Indentation/style**: appears mixed across files (2-space and 4-space indentation both appear).

## Naming conventions (observed)

- **Modules/files**: `snake_case.py` under `src/`
- **Functions**: `snake_case` (e.g., `load_session`, `get_driver_colors`)
- **Classes**: `PascalCase` (e.g., `SettingsManager`, `BayesianTyreDegradationModel`)
- **Constants**: uppercase (e.g., `FPS`, `DT` in `src/f1_data.py`)
- **Private helpers**: underscore prefix (e.g., `_compute_safety_car_positions`)

## Git & collaboration conventions

### Line endings / attributes

- `*.gitattributes` contains:
  - `* text=auto` (normalize text files, typically to LF on checkout/commit depending on Git settings).

### Ignored files (high signal)

From `.gitignore`:

- `venv/`
- `.fastf1-cache/`
- `computed_data/`
- `__pycache__/`, `.mypy_cache/`
- local artifacts like `output_animation.mp4`, `still_frame.png`

### Branch/commit conventions

- **No explicit branch naming or commit message conventions were found** in the repository (no `CONTRIBUTING.md`, no CI-enforced rules, no commitlint config).
- Contribution guidance exists at a high level in `roadmap.md` (issues first, PRs scoped, include visuals for UI changes).

## Tooling-related config (non-product code)

- `.claude/package.json` exists and is minimal (`{"type":"commonjs"}`); it appears related to assistant/tooling, not application runtime.

