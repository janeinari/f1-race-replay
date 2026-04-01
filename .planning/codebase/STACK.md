# Stack

## Overview
- **App type**: Desktop GUI for replaying F1 sessions (track visualization + telemetry/insights windows)
- **Primary language**: **Python**
- **Primary OS target**: Cross-platform (Windows/macOS/Linux implied), with explicit Windows setup steps in `README.md`

## Languages
- **Python 3.11+** (documented requirement in `README.md`)
- **JavaScript (Node)**: Present only for tooling in `.claude/` (not part of the app runtime)

## Frameworks / UI
- **Arcade** (`arcade`): Main rendering/game loop for the race replay visualization.
- **PySide6 (Qt for Python)**: GUI windows (race selection, insights menu, telemetry viewer, settings dialogs).
- **Pyglet**: Pulled in as a dependency (commonly used by Arcade).

## Data / Analysis Libraries
- **FastF1** (`fastf1`, `fastf1.plotting`): Session loading, telemetry, track status, schedule.
- **pandas**, **numpy**: Telemetry processing, resampling, data shaping.
- **matplotlib**: Listed dependency (likely for charts/plots in insights).
- **rich**, **questionary**: CLI UX (selection prompts, formatted output).

## Notable runtime dependency mismatch
- `src/f1_data.py` imports `scipy.spatial.cKDTree`, but **`scipy` is not listed** in `requirements.txt`.
  - If the Safety Car simulation path executes, runtime will likely require adding `scipy` to dependencies.

## Entrypoints
- **Main entrypoint**: `main.py`
  - Runs **GUI** by default (PySide6 `RaceSelectionWindow`)
  - Supports **CLI** flow via `--cli`
  - Runs **viewer** via `--viewer` (with flags like `--year`, `--round`, `--qualifying`, `--sprint`, `--no-hud`, `--refresh-data`)
- **Replay runtime**: `src/run_session.py` → `F1RaceReplayWindow` (Arcade) + launches insights menu as a separate process
- **Insights/telemetry windows**:
  - `python -m src.gui.insights_menu`
  - `python -m src.insights.telemetry_stream_viewer`
  - `python -m src.gui.example_pit_wall_window` (example pattern)

## Repo layout (high-signal)
- `main.py`: CLI/GUI selection + session dispatch
- `src/f1_data.py`: FastF1 session loading + telemetry extraction/resampling + computed-data caching + Safety Car simulation
- `src/interfaces/`: Replay modes (`race_replay.py`, `qualifying.py`)
- `src/gui/`: Qt windows (race selection, insights menu, settings dialog, PitWallWindow base)
- `src/services/stream.py`: Local TCP telemetry stream server/client (in-process + Qt thread client)
- `src/lib/`: Settings/time/season/tyres helpers

## Build / Dev Tooling
- **Dependency install**: `pip install -r requirements.txt`
- **Virtualenv**: Manual (`python -m venv venv`) per `README.md`
- **No package/build config detected**: no `pyproject.toml`, `setup.py`, `Makefile`, `Dockerfile`, or `docker-compose.yml` in repo root.

## Runtime behavior & requirements
- **Network**: Requires internet access for FastF1 to download session data (unless already cached).
- **Filesystem**:
  - FastF1 cache default: `.fastf1-cache/` (configurable)
  - Computed telemetry cache: `computed_data/` (pickle files)
  - User settings file:
    - Windows: `%APPDATA%/F1RaceReplay/settings.json`
    - macOS/Linux: `~/.config/f1-race-replay/settings.json`
- **Local IPC**:
  - Telemetry stream over TCP on `localhost:9999` (broadcast JSON lines to insights windows).

