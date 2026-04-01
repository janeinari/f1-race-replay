---
phase: 01-podman-gui-runtime
plan: 01
subsystem: infra
tags: [podman, wslg, x11, pyside6, qt, linux-arm64]

requires: []
provides:
  - "Podman Containerfile for linux/arm64 with Qt/X11 + OpenGL probe tooling"
  - "README Podman (Windows) instructions for WSLg/X11 mode and OpenGL gating"
affects: [podman-gui-runtime, local-dev, docs]

tech-stack:
  added: [podman Containerfile, x11-utils, mesa-utils]
  patterns: ["WSLg/X11 run mode documented with explicit env/mounts", "OpenGL viability gated via glxinfo probe"]

key-files:
  created: [Containerfile, .containerignore]
  modified: [README.md]

key-decisions:
  - "Document WSLg/X11 as the primary GUI path; route to noVNC fallback if display/GL fails."
patterns-established:
  - "Container runs assume Podman machine linux/arm64 (aarch64) and verify via podman inspect."

requirements-completed: [CONT-01, CONT-03, CONT-05]

duration: 30min
completed: 2026-04-01
---

# Phase 01: Podman GUI runtime — Plan 01 Summary

**Added a linux/arm64 Podman image and documented WSLg/X11 GUI run + OpenGL probe for running the Qt race selection from inside a container on Windows.**

## Performance

- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Added `Containerfile` and `.containerignore` suitable for the Podman machine’s `linux/arm64` architecture, including X11 and OpenGL probe tooling (`xdpyinfo`, `glxinfo`).
- Added a `README.md` “Podman (Windows)” section with a copy/pasteable WSLg/X11 run mode for the Qt GUI race selection.
- Documented an explicit Arcade/OpenGL risk gate using `glxinfo -B` plus fallback guidance.

## Task Commits

1. **Task 1: Add linux/arm64 Podman Containerfile with Qt/X11 + OpenGL probe tooling** — `3e0f82e`
2. **Task 2: Document WSLg/X11 run mode (primary) + troubleshooting + Arcade/OpenGL risk gate** — `d0932b9`

## Files Created/Modified
- `Containerfile` — Podman image with Qt/X11 runtime deps plus `xdpyinfo`/`glxinfo` tooling.
- `.containerignore` — reduces build context; excludes caches and planning artifacts.
- `README.md` — Podman (Windows) WSLg/X11 mode, smoke checks, OpenGL probe, and fallback routing.

## Decisions Made
None — followed plan as specified.

## Deviations from Plan
None — plan executed as written.

## Issues Encountered
None.

## User Setup Required
None — no external services require manual configuration.

## Next Phase Readiness
- Ready to implement Plan `01-02` (run scripts, noVNC fallback target/tag, and smoke automation).
- Remaining risk: Arcade/OpenGL viability depends on `glxinfo -B` results on this machine.

---

*Phase: 01-podman-gui-runtime*  
*Completed: 2026-04-01*

