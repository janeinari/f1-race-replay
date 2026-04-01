---
phase: 01-podman-gui-runtime
plan: 02
subsystem: infra
tags: [podman, wslg, x11, novnc, websockify, vnc, linux-arm64]

requires:
  - phase: 01-podman-gui-runtime
    provides: "Base linux/arm64 app image and WSLg/X11 docs (Plan 01-01)"
provides:
  - "PowerShell run scripts for WSLg/X11 mode with persistent cache volumes"
  - "noVNC build target and run script for browser-based GUI fallback"
  - "Smoke checks that gate X11/Qt and optionally probe OpenGL (glxinfo -B)"
affects: [podman-gui-runtime, local-dev, docs]

tech-stack:
  added: [novnc, websockify, xvfb, fluxbox, x11vnc]
  patterns: ["Named volumes by default for remote Podman", "GUI fallback path from WSLg/X11 to noVNC"]

key-files:
  created:
    - scripts/podman/run-wslg.ps1
    - scripts/podman/run-novnc.ps1
    - scripts/podman/smoke.ps1
  modified:
    - Containerfile
    - README.md

key-decisions:
  - "Run smoke checks from the host (PowerShell) by invoking podman, avoiding repo bind-mounts into the container."
  - "Provide a dedicated Containerfile target (`novnc`) and a separate image tag (`f1-race-replay:podman-novnc`) for reproducibility."
patterns-established:
  - "Scripts default to named volumes (f1rr-fastf1-cache, f1rr-computed-data) for cache persistence across container runs."

requirements-completed: [CONT-02, CONT-04, DX-01]

duration: 45min
completed: 2026-04-01
---

# Phase 01: Podman GUI runtime — Plan 02 Summary

**Added one-command Podman scripts plus a noVNC browser fallback and smoke checks for GUI and OpenGL viability.**

## Performance

- **Tasks:** 3
- **Files modified:** 6

## Accomplishments
- Added `scripts/podman/run-wslg.ps1` to run the base image with persistent cache volumes and optional vGPU wiring flags.
- Added a `novnc` build target and `scripts/podman/run-novnc.ps1` to expose the Qt GUI through `http://localhost:6080/` when WSLg/X11 fails.
- Added `scripts/podman/smoke.ps1` so `run-wslg.ps1 -Smoke` provides a clear PASS/FAIL for X11/Qt and optional `glxinfo -B` probe guidance.

## Task Commits

1. **Task 1: Add PowerShell run scripts for WSLg/X11 mode with persistent caches (DX-01)** — `e5509e6`
2. **Task 2: Implement noVNC fallback run script (browser GUI) + container-side desktop** — `3aae689`
3. **Task 3: Add smoke check script with gated OpenGL probe + documented Arcade fallback routing** — `d92aeaf`

## Files Created/Modified
- `Containerfile` — adds `novnc` build target and `f1-race-replay:podman-novnc` runtime components.
- `scripts/podman/run-wslg.ps1` — WSLg/X11 run wrapper + cache volumes + optional GPU flags.
- `scripts/podman/run-novnc.ps1` — builds/runs the noVNC target and publishes port `6080`.
- `scripts/podman/smoke.ps1` — smoke checks for X11/Qt and optional OpenGL probe output.
- `README.md` — documents Mode B (noVNC) and points to scripts for recommended usage.

## Decisions Made
None — followed plan as specified.

## Deviations from Plan
None — plan executed as written.

## Issues Encountered
- `rg` (ripgrep) is not available in this Windows environment, so script verification uses runtime execution rather than `rg`-based checks.

## User Setup Required
None.

## Next Phase Readiness
- Phase 01 is ready for phase-level verification (WSLg/X11 success depends on display wiring; noVNC provides the supported fallback).

---

*Phase: 01-podman-gui-runtime*  
*Completed: 2026-04-01*

