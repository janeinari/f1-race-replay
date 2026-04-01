---
status: testing
phase: 01-podman-gui-runtime
source: [01-01-SUMMARY.md, 01-02-SUMMARY.md, 01-VERIFICATION.md]
started: 2026-04-01T13:15:00Z
updated: 2026-04-01T13:29:00Z
---

## Current Test

[testing paused — 1 item blocked]

## Tests

### 1. Build + inspect linux/arm64 images (base + noVNC)
expected: Both images build and inspect as linux/arm64 (or linux/aarch64)
result: pass

### 2. Mode A: WSLg/X11 smoke checks
expected: `scripts/podman/run-wslg.ps1 -Smoke` prints `Qt OK` and exits 0
result: issue
reported: "xdpyinfo: unable to open display \":0\" (run-wslg.ps1 -Smoke fails; suggests noVNC fallback)"
severity: blocker

### 3. Mode B: noVNC fallback
expected: `scripts/podman/run-novnc.ps1` serves `http://localhost:6080/` and the Qt race selection window is visible and interactive in the browser session
result: pass

### 4. OpenGL probe classification
expected: `scripts/podman/run-wslg.ps1 -WithGpu -Smoke` runs `glxinfo -B`, and the output is clearly classifiable (accelerated vs llvmpipe vs failure) with fallback guidance matching the outcome
result: blocked
blocked_by: other
reason: "Cannot run OpenGL probe because X11/WSLg is unavailable: xdpyinfo unable to open display :0, so smoke script exits before glxinfo."

## Summary

total: 4
passed: 2
issues: 1
pending: 0
skipped: 0
blocked: 1

## Gaps

- truth: "WSLg/X11 smoke checks print `Qt OK` and exit 0"
  status: failed
  reason: "User reported: xdpyinfo unable to open display :0; run-wslg.ps1 -Smoke fails and routes to noVNC fallback"
  severity: blocker
  test: 2
  root_cause: ""
  artifacts: []
  missing: []
  debug_session: ""
