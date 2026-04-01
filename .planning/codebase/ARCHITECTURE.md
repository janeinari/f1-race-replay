# Codebase Architecture (F1 Race Replay)

## What this repo is

- **Type**: Local desktop Python app (no hosted server)
- **Primary UI**: `arcade` (replay visualizations)
- **Secondary UI**: `PySide6` (Qt) for the session-selection GUI and “Insights” windows
- **Data source**: `FastF1` for F1 session telemetry, track status, schedule metadata
- **Optional side-channel**: TCP telemetry streaming on `localhost:9999` to drive auxiliary windows

## Runtime components

- **Launcher / entrypoint**: `main.py`
  - Starts **GUI race selection** by default (Qt)
  - Supports **CLI selection** (`--cli`)
  - Supports direct “viewer” mode with flags (`--viewer --year <Y> --round <N> ...`)
- **Race selection UIs**
  - **GUI**: `src/gui/race_selection.py` (Qt `RaceSelectionWindow`)
  - **CLI**: `src/cli/race_selection.py` (questionary + rich)
- **Replay windows (Arcade)**
  - **Race/Sprint replay**: `src/interfaces/race_replay.py` (`F1RaceReplayWindow`)
  - **Qualifying replay**: `src/interfaces/qualifying.py` (`QualifyingReplay`)
- **Insights / “pit wall” windows (Qt)**
  - **Insights menu**: `src/gui/insights_menu.py` (launches other insight windows)
  - **Pit wall base class**: `src/gui/pit_wall_window.py` (`PitWallWindow`)
  - **Example / concrete insights**: `src/insights/*.py`
- **Telemetry streaming**
  - **Server (in replay process)**: `src/services/stream.py` (`TelemetryStreamServer`)
  - **Client (in insights windows)**: `src/services/stream.py` (`TelemetryStreamClient`, Qt `QThread`)

## High-level layers & responsibilities

### 1) Data acquisition and preprocessing (FastF1 → “frames”)

- **Module**: `src/f1_data.py`
- **Responsibilities**:
  - Enable FastF1 cache (`enable_cache()`) using app settings
  - Load sessions (`load_session(year, round, session_type)`)
  - Extract / resample telemetry to a uniform FPS timeline (default \(25\) FPS)
  - Build per-frame payloads:
    - **Race frames**: `{"t", "lap", "drivers": {code: {...}}}` plus optional `weather`, and computed `safety_car`
    - **Qualifying frames**: per-driver segment telemetry frames and DRS zones
  - Cache computed outputs to `computed_data/*.pkl` (pickle) unless `--refresh-data` is present
  - Compute track-status intervals from `session.track_status`
  - Simulate safety car positions in `_compute_safety_car_positions()` and attach `frame["safety_car"]`

### 2) Visualization & interaction (Arcade windows)

- **Race/Sprint**: `src/interfaces/race_replay.py`
  - Draws:
    - Track polylines derived from an “example lap”
    - Cars (circles), optional driver labels, DRS zones, finish line
    - HUD components (leaderboard, weather, progress bar, controls, session info banner)
    - Safety car visualization when `frame["safety_car"]` exists
  - Handles:
    - Playback (pause/seek/speed), selection, resize scaling
    - Broadcasting telemetry state (current frame + session state) to the stream server
- **Qualifying**: `src/interfaces/qualifying.py`
  - Displays qualifying results and, on demand, loads driver segment telemetry
  - Renders stacked charts (speed/gear/throttle+brake) and a track map with driver markers

### 3) UI composition (UI components)

- **Module**: `src/ui_components.py`
- **Role**: UI widgets rendered inside Arcade windows (leaderboard, legends, controls, progress bar, etc.), plus helper functions like building track geometry and extracting race events.

### 4) “Pit wall” insight windows (Qt)

- **Base class**: `src/gui/pit_wall_window.py`
  - Encapsulates:
    - Starting `TelemetryStreamClient`
    - Wiring Qt signals for data, connection status, and errors
    - Status bar (connection indicator + message counter)
    - Cleanup on close
- **Insights menu**: `src/gui/insights_menu.py`
  - Separate Qt process started alongside replay (via `src/run_session.launch_insights_menu()`)
  - Launches other insight windows and keeps references to avoid garbage collection
- **Example insight windows**: `src/insights/*`
  - Implement domain-specific telemetry displays by subclassing `PitWallWindow`

### 5) Telemetry streaming transport (TCP JSON lines)

- **Server**: `TelemetryStreamServer` in `src/services/stream.py`
  - Accepts multiple TCP clients
  - Sends newline-delimited JSON messages (`json.dumps(data) + "\n"`)
- **Client**: `TelemetryStreamClient` in `src/services/stream.py`
  - Runs in a Qt thread (`QThread`)
  - Reconnect loop with status signals
  - Emits `data_received` with parsed JSON objects

## Main flows (how things are wired)

### Flow A: Default GUI selection → race/sprint replay

- `main.py`
  - Creates `QApplication` and shows `RaceSelectionWindow`
- `src/gui/race_selection.py`
  - User picks year/weekend/session
  - Spawns a new python process running `main.py --viewer ... --ready-file <temp>`
  - Waits for the replay process to create the ready file, then closes the loading dialog
- `main.py` (viewer mode)
  - `load_session()` then `enable_cache()`
  - `get_race_telemetry()` builds frames (and caches to `computed_data/`)
  - Chooses an “example lap” (prefers qualifying lap for DRS; falls back to fastest race lap)
  - Calls `launch_insights_menu()` (starts `python -m src.gui.insights_menu` in a background thread)
  - Calls `run_arcade_replay(...)`
- `src/run_session.py` → `run_arcade_replay(...)`
  - Instantiates `F1RaceReplayWindow` and starts Arcade event loop (`arcade.run()`)
- `src/interfaces/race_replay.py`
  - If telemetry is enabled, starts `TelemetryStreamServer` on `localhost:9999`
  - Each update tick broadcasts the current frame + playback state to connected clients

### Flow B: CLI selection → viewer

- `main.py --cli` → `src/cli/race_selection.py:cli_load()`
  - Prompts year/round/session and spawns `main.py --viewer ...`

### Flow C: Qualifying replay

- `main.py --viewer --qualifying` (or `--sprint-qualifying`)
  - `get_quali_telemetry(...)` builds a results table + per-driver telemetry sets
  - `run_qualifying_replay(...)` starts the qualifying Arcade window
- `src/interfaces/qualifying.py`
  - Clicking a driver triggers telemetry loading (from preloaded store or on-demand)
  - Playback uses time-based indexing rather than raw frame stepping

### Flow D: Insights windows consuming the telemetry stream

- `src/gui/insights_menu.py` launches windows (e.g. `DriverTelemetryWindow`, `TelemetryStreamViewer`)
- Windows connect via `TelemetryStreamClient(host='localhost', port=9999)`
- They render live analytics independent of the replay window (separate Qt UI)

## State and data formats

- **Cached computed data**: `computed_data/*.pkl` (pickle)
  - Race cache stores dict with `frames`, `driver_colors`, `track_statuses`, `total_laps`, `max_tyre_life`
  - Quali cache stores dict with `results`, `telemetry`, `max_speed`, `min_speed`
- **In-memory frame shape (race)**:
  - `frame["drivers"][code]` includes position, lap, distance, tyre info, and telemetry scalars
  - Optional `frame["weather"]`
  - Optional `frame["safety_car"]` with `x`, `y`, `phase`, `alpha`
- **Telemetry stream message**: wrapper containing `frame`, `frame_index`, `track_status`, playback state, and `driver_colors`

## Notable dependencies (by usage)

- **UI**: `arcade`, `pyglet` (Arcade backend), `PySide6`
- **Data**: `fastf1`, `pandas`, `numpy`
- **Math/geometry**: `scipy` is used (e.g. `scipy.spatial.cKDTree`) but is **not listed** in `requirements.txt` in this snapshot
- **CLI**: `questionary`, `rich`
- **Plotting**: `matplotlib` (for some insight windows)

## Notable uncertainties / drift

- `telemetry.md` documents running with a `--telemetry` flag, but `main.py` in this snapshot does not parse `--telemetry` and the race replay currently passes `enable_telemetry=True` unconditionally.
- `requirements.txt` omits some imports used in code (notably `scipy`, and `matplotlib` is used in insights).

