# Codebase Concerns (risks & debt)

## Architecture & complexity hotspots

- **Monolithic “god module” for telemetry**: `src/f1_data.py` mixes FastF1 I/O, multiprocessing, resampling math, frame formatting, weather/track-status enrichment, Safety Car simulation, and on-disk caching. This concentrates complexity and makes changes risky (hard to test in isolation, hard to profile, more merge conflicts).
- **Multiple UI paradigms interleaved**: Arcade replay + PySide6 windows + subprocess-spawned tools are all present (`main.py`, `src/interfaces/*`, `src/gui/*`, `src/insights/*`). The control flow crosses process boundaries (GUI spawns `main.py` via `subprocess.Popen`), which can complicate debugging/ownership (`src/gui/race_selection.py`).
- **Template TODOs likely to ship**: `src/gui/pit_wall_window_template.py` contains multiple TODO placeholders that may be copied into real windows without being fully hardened.

## Reliability & error handling

- **Broad exception catching can hide root causes**: many modules catch `Exception` (and sometimes ignore it) rather than handling expected failures explicitly, which can mask data/IO bugs and make UI failures appear “silent”:
  - `main.py` has a broad try/except around qualifying-lap loading and falls back (`try: load_session(... 'Q') ... except Exception as e: ...`).
  - Multiple broad catches appear across UI and services (`src/services/stream.py`, `src/gui/race_selection.py`, `src/gui/insights_menu.py`, `src/interfaces/*`, etc.).
- **Thread/process lifecycle edge cases**:
  - Background threads are daemonized in several places (`src/services/stream.py`, `src/run_session.py`), which can drop cleanup on exit and make shutdown ordering nondeterministic.
  - GUI spawns a detached playback process and uses a “ready file” handshake with polling; failures can be hard to diagnose if the child exits early (`src/gui/race_selection.py`, `src/run_session.py`).

## Security & safety concerns

- **Unsafe deserialization via `pickle`**:
  - Telemetry cache is loaded with `pickle.load()` from `computed_data/*.pkl` (`src/f1_data.py`). If those files can be modified by an attacker (or come from untrusted sources), this is arbitrary code execution on load.
  - Mitigation direction: use a safer format (JSON/MessagePack) for untrusted caches, add integrity checks, or restrict cache directory permissions + clearly document “do not share caches”.
- **Unauthenticated local socket telemetry stream**:
  - A TCP server broadcasts JSON frames on `localhost:9999` with no auth, no message framing beyond newline, and minimal backpressure handling (`src/services/stream.py`, mentioned in `telemetry.md`).
  - Risk is mostly local (loopback), but any local process can connect and receive session data; error cases (port already in use, too many clients) are not strongly handled.
- **Subprocess launching from UI**:
  - Insights menu launches a module via `subprocess.Popen([sys.executable, "-m", "src.insights.telemetry_stream_viewer"])` (`src/gui/insights_menu.py`).
  - Race selection GUI spawns `main.py` with arguments (`src/gui/race_selection.py`). While arguments are built as a list (good), this still increases attack surface if environment/path is hostile (e.g., compromised `PYTHONPATH`, unexpected working directory assumptions).

## Performance pitfalls

- **High CPU/memory telemetry pipeline**:
  - `src/f1_data.py` uses multiprocessing (`Pool.map`) and then interpolates multiple arrays per driver onto a global timeline (`np.interp(...)` for many arrays). This is likely the dominant runtime and a memory hotspot (large timeline arrays * drivers * fields).
  - Disk caching is used to reduce recomputation, but cache invalidation/versioning is not obvious (schema changes can break loads).
- **Rendering/UI performance already noted as an issue**:
  - `roadmap.md` explicitly calls out lag during race replay and UI decluttering as ongoing needs.
- **Matplotlib + Qt embedding**:
  - `src/insights/driver_telemetry_window.py` uses Matplotlib with `QtAgg`. This can be heavy and can degrade responsiveness if updates are frequent without throttling.

## Data correctness & domain assumptions

- **Simulated Safety Car position**:
  - Safety Car is simulated relative to the leader due to missing real telemetry (`README.md` describes this; computation is in `src/f1_data.py` via `_compute_safety_car_positions()`).
  - This is a known “approximation”; downstream insights may treat SC positions as ground truth unless clearly labeled in UI/exports.
- **Known leaderboard inaccuracies**:
  - Documented in `README.md` as a known issue, implying correctness trade-offs in position inference and pit/finish handling.

## Testing & quality gaps

- **No project tests discovered**:
  - The repo contains workflow/templates about adding tests, but no actual `tests/` suite or test files were found via filename patterns (e.g., `test_*.py`, `*_test.py`).
  - Risk: regressions in telemetry math/UI flows are likely to slip through; integration bugs across GUI + playback process are hard to catch without automation.
- **Dependency versions are unpinned**:
  - `requirements.txt` lists packages without version pins. This can cause non-reproducible installs and breakage when upstream releases change APIs/behavior (notably `fastf1`, `arcade`, `pyside6`, `pyglet`).

## Documentation & ownership clarity

- **Docs exist but dev-facing contracts are implicit**:
  - Strong high-level docs exist (`README.md`, `telemetry.md`, `docs/*`), but “what is stable API vs internal” isn’t clearly declared for telemetry schema, cache schema, and stream protocol versioning.
- **Ownership is informal**:
  - `roadmap.md` mentions one person working on the GUI menu, but module-level ownership (who maintains `src/f1_data.py` vs UI vs streaming) is not codified; this can slow reviews and refactors.

## Suggested high-value follow-ups (non-exhaustive)

- **Harden cache/serialization**: add cache versioning + safer serialization or explicit “trusted-only” guardrails (`src/f1_data.py`).
- **Add minimal test scaffolding**: smoke tests for session loading, cache round-trip, stream encode/decode, and a couple of deterministic unit tests for resampling/time utilities (`src/lib/time.py`, `src/services/stream.py`).
- **Introduce structured logging**: replace `print()` + broad exceptions with a consistent logger and clearer error propagation (especially across threads/processes).
- **Performance profiling budget**: profile `src/f1_data.py` pipeline and UI redraw loops; document the biggest wins and add guardrails (throttling, caching, incremental rendering).

