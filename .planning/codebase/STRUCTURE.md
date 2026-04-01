# Codebase Structure

Repository root: `f1-race-replay/`

## Top-level layout

- **`main.py`**: Primary entrypoint / launcher.
  - Default: starts Qt GUI session-selection window.
  - Options: `--cli` for terminal selection, `--viewer` for direct replay.
- **`src/`**: Application source code (data, UI, replay windows, streaming, insights).
- **`resources/`**: Images/assets used by the UI (previews, screenshots, optional background).
- **`images/`**: Additional imagery (project/media assets; not directly referenced in code from this scan).
- **`docs/`**: Developer documentation for extending insights windows.
- **`.planning/`**: Planning and internal project artifacts (this mapping output lives in `.planning/codebase/`).
- **`.github/`**: GitHub templates/workflows and automation.
- **`.cursor/`**: Cursor tooling/workflow configuration.
- **`.claude/`**: Assistant tooling/config (includes a `package.json` for assistant workflows, not app runtime).
- **`requirements.txt`**: Python dependencies (note: may be incomplete vs current imports).
- **`README.md`**: Project overview, usage, and feature documentation.
- **`telemetry.md`**: Telemetry stream demo documentation and data format notes.
- **`roadmap.md`**: Project roadmap / vision.
- **`contributors.md`**: Contributor acknowledgements.
- **`.gitignore` / `.gitattributes`**: Git configuration.

## `src/` breakdown

### Entrypoints / orchestration

- **`src/run_session.py`**
  - `run_arcade_replay(...)`: instantiates the main Arcade replay window and calls `arcade.run()`.
  - `launch_insights_menu()`: starts `python -m src.gui.insights_menu` in a background thread/process.

### Data acquisition + preprocessing

- **`src/f1_data.py`**
  - FastF1 cache enablement and session loading.
  - Telemetry extraction/resampling into per-frame payloads at a fixed FPS.
  - Qualifying telemetry extraction for Q1/Q2/Q3 and chart-ready frames.
  - Track status formatting and weather resampling.
  - Safety car position simulation per frame.
  - Computed-data caching to `computed_data/*.pkl` (created at runtime).

### Arcade replay “interfaces” (rendering + interaction)

- **`src/interfaces/race_replay.py`**
  - Main race/sprint visualization window (`F1RaceReplayWindow`).
  - Starts telemetry stream server (when enabled) and broadcasts frame/state.
  - Uses components in `src/ui_components.py` for HUD and interaction.
- **`src/interfaces/qualifying.py`**
  - Qualifying results + telemetry viewer window (`QualifyingReplay`).
  - Draws charts and track map; loads per-driver telemetry.

### UI components (Arcade)

- **`src/ui_components.py`**
  - Reusable HUD components: leaderboard, weather, legend, controls, progress bar, session info banner, etc.
  - Track-building helpers (from example lap telemetry) and drawing helpers.

### GUI (Qt)

- **`src/gui/race_selection.py`**
  - Qt “Session Selection” window (year/race/weekend selection, spawns `main.py --viewer ...`).
  - Uses `--ready-file` handshake for showing a loading dialog until replay is ready.
- **`src/gui/insights_menu.py`**
  - Qt “Insights Menu” window to launch insight tools (viewer, driver telemetry, track map, examples).
- **`src/gui/pit_wall_window.py`**
  - `PitWallWindow` base class: connects to telemetry stream client and standardizes status bar + cleanup.
- **`src/gui/pit_wall_window_template.py`**
  - Template for quickly creating new pit wall windows.
- **`src/gui/settings_dialog.py`**
  - Qt settings UI (pairs with `src/lib/settings.py` for persistence).

### CLI

- **`src/cli/race_selection.py`**
  - Terminal wizard (questionary + rich) to choose session, then spawns `main.py --viewer ...`.

### Insights (Qt windows / auxiliary tools)

- **`src/insights/telemetry_stream_viewer.py`**
  - Debug UI that shows raw JSON messages + parsed summary.
- **`src/insights/driver_telemetry_window.py`**
  - Live telemetry charts for a selected driver (Matplotlib + Qt), consumes telemetry stream.
- **`src/insights/track_position_window.py`**
  - Track position map driven by streamed telemetry (consumes telemetry stream).
- **`src/insights/example_pit_wall_window.py`**
  - Example `PitWallWindow` implementation.

### Services

- **`src/services/stream.py`**
  - Telemetry stream transport:
    - `TelemetryStreamServer` (TCP server) for broadcasting JSON lines to multiple clients.
    - `TelemetryStreamClient` (Qt `QThread`) for connecting/reconnecting and emitting parsed messages.

### Library / shared utilities

- **`src/lib/settings.py`**: app configuration (notably FastF1 cache location).
- **`src/lib/season.py`**: default season/year selection helper.
- **`src/lib/time.py`**: time parsing/formatting utilities.
- **`src/lib/tyres.py`**: tyre-compound mapping utilities.

### Modelling / analytics

- **`src/tyre_degradation_integration.py`**: integrates tyre degradation modeling into the race replay UI (used by `F1RaceReplayWindow`).
- **`src/bayesian_tyre_model.py`**: Bayesian tyre model implementation (used by the integration layer).

## Key “wiring” points (where flows connect)

- **App startup**: `main.py`
  - Imports `src.f1_data` for data loading and `src.run_session` to launch replays/insights.
- **Replay runtime**: `src/interfaces/race_replay.py`
  - Imports `TelemetryStreamServer` from `src/services/stream.py` and broadcasts telemetry state.
- **Insights runtime**: `src/gui/pit_wall_window.py` and `src/services/stream.py`
  - Uses `TelemetryStreamClient` to connect to the replay’s stream and fan out frames to insights windows.

## Generated / runtime directories (not committed)

- **`.fastf1-cache/`**: FastF1 on-disk cache (created on first run; location configurable via settings).
- **`computed_data/`**: Cached precomputed telemetry (`*.pkl`) created by `src/f1_data.py`.

