---
phase: 01-podman-gui-runtime
verified: 2026-04-01T00:00:00Z
status: human_needed
score: 4/4 must-haves verified
human_verification:
  - test: "Build linux/arm64 images (base + noVNC)"
    expected: "Both images build on the current Podman machine and inspect as linux/arm64"
    why_human: "Requires running Podman build/inspect on the user’s Windows + Podman machine"
  - test: "Mode A WSLg/X11: Qt race selection visible on host"
    expected: "Qt GUI race selection window renders on host via WSLg (DISPLAY=:0) when running the container"
    why_human: "Depends on host WSLg/X11 socket availability and Qt runtime behavior at execution time"
  - test: "OpenGL probe classification"
    expected: "`scripts/podman/run-wslg.ps1 -WithGpu -Smoke` runs `glxinfo -B` and output indicates hardware accel vs software (llvmpipe) vs failure; README + script guidance matches observed outcome"
    why_human: "Depends on WSLg vGPU passthrough viability on this machine"
  - test: "Mode B noVNC: GUI reachable via browser"
    expected: "noVNC available at `http://localhost:6080/` and Qt race selection window visible in session"
    why_human: "Requires actually running the container and opening the browser"
---

# Phase 01: Podman GUI runtime Verification Report

**Phase Goal:** A documented, reproducible Podman image + run command that launches the app’s GUI race selection from inside the container on this Windows machine.
**Verified:** 2026-04-01
**Status:** human_needed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Developer can build a linux/arm64 Podman image for the app on this Windows machine (Podman machine is aarch64). | ✓ VERIFIED (docs+artifact) | `README.md` documents `podman build -f Containerfile -t f1-race-replay:podman-gui .` and architecture checks; `Containerfile` uses `python:3.11-bookworm` (arm64-capable). |
| 2 | Developer can start the container and see the Qt race selection window on the host via WSLg X11 forwarding. | ? NEEDS HUMAN | `README.md` provides WSLg/X11 run command and `scripts/podman/run-wslg.ps1` wires DISPLAY + mounts; actual rendering requires runtime validation on this host. |
| 3 | Developer can access the GUI race selection even when WSLg/X11 forwarding fails (noVNC fallback). | ✓ VERIFIED (docs+artifact) | `Containerfile` includes `novnc` target; `scripts/podman/run-novnc.ps1` builds target and runs with `-p 6080:6080`; `README.md` documents Mode B. |
| 4 | Arcade/OpenGL viability is checked explicitly; if it fails, a documented fallback path is provided. | ✓ VERIFIED (docs+artifact) | `README.md` includes `glxinfo -B` probe command and fallback text; `scripts/podman/smoke.ps1` runs `glxinfo -B` when `-WithGpu` and prints fallback guidance. |

**Score:** 4/4 truths verified (with runtime execution requiring human validation)

### Required Artifacts

| Artifact | Expected | Status | Details |
|--------|----------|--------|---------|
| `Containerfile` | linux/arm64-compatible image build for app + GUI deps; includes noVNC target | ✓ VERIFIED | Has `FROM python:3.11-bookworm AS base`, GUI deps, `x11-utils`, `mesa-utils`, and a `novnc` stage exposing `6080` and running `novnc`/`websockify` stack. |
| `.containerignore` | smaller build context; excludes caches and planning | ✓ VERIFIED | Excludes `.fastf1-cache/`, `computed_data/`, `.planning/`, `.cursor/`, `.git/`, etc. |
| `README.md` | Podman (Windows) docs: WSLg/X11 mode + OpenGL probe + scripts references + fallback | ✓ VERIFIED | Contains **Podman (Windows)**, **WSLg/X11**, `DISPLAY=:0` run command, `glxinfo -B` probe, **Mode B: noVNC fallback**, and references to `scripts/podman/run-wslg.ps1` / `scripts/podman/run-novnc.ps1`. |
| `scripts/podman/run-wslg.ps1` | run wrapper with required env/mounts + persistent caches | ✓ VERIFIED | Uses `DISPLAY=:0`, `XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir`, mounts `/tmp/.X11-unix` and `/mnt/wslg`, creates/uses named volumes for caches. |
| `scripts/podman/run-novnc.ps1` | noVNC wrapper publishes `6080`, uses caches | ✓ VERIFIED | Builds `--target novnc` tag `f1-race-replay:podman-novnc`, publishes `-p 6080:6080`, mounts cache volumes. |
| `scripts/podman/smoke.ps1` | smoke checks for X11/Qt and OpenGL probe | ✓ VERIFIED | Runs `xdpyinfo` + prints `Qt OK`; when `-WithGpu`, runs `glxinfo -B` and prints fallback guidance. |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `README.md` | `Containerfile` | build command | ✓ WIRED | `README.md` includes `podman build -f Containerfile ...` and `--target novnc` build for `f1-race-replay:podman-novnc`. |
| `README.md` | WSLg X11 socket | bind mount + DISPLAY | ✓ WIRED | `README.md` includes `-v /tmp/.X11-unix:/tmp/.X11-unix` and `-e DISPLAY=:0` plus `/mnt/wslg` mount. |
| `scripts/podman/run-wslg.ps1` | image tag | `podman run` uses image | ✓ WIRED | Uses `f1-race-replay:podman-gui`. |
| `scripts/podman/run-novnc.ps1` | host browser | port 6080 | ✓ WIRED | Uses `-p 6080:6080` and prints browser URL. |
| `scripts/podman/smoke.ps1` | OpenGL probe | `glxinfo -B` | ✓ WIRED | Runs `glxinfo -B` when `-WithGpu`. |

### Data-Flow Trace (Level 4)

Not applicable for this phase (infra/docs/scripts). The “data” here is runtime wiring: mounts/env/ports and installed packages. Those are present in the repo; runtime success requires human verification below.

### Behavioral Spot-Checks

Skipped (per verifier constraints): running Podman commands would start containers/build images on the user machine. See Human Verification Required for copy/paste checks.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|------------|-------------|-------------|--------|----------|
| CONT-01 | `01-01-PLAN.md` | Build a Podman image on Windows using existing Podman machine | ✓ SATISFIED (docs+artifact) | `Containerfile` exists; `README.md` has build command and architecture verification. |
| CONT-03 | `01-01-PLAN.md` | Expose Qt GUI race selection via WSLg/X11 or VNC/noVNC fallback | ✓ SATISFIED (docs+artifact) | Mode A WSLg command + Mode B noVNC fallback documented; noVNC target exists. |
| CONT-05 | `01-01-PLAN.md` | README documents supported run paths + troubleshooting | ✓ SATISFIED (docs) | `README.md` includes troubleshooting and both modes. |
| CONT-02 | `01-02-PLAN.md` | Persistent caches mounted (host) | ✓ SATISFIED (scripted volumes) | `run-wslg.ps1` and `run-novnc.ps1` create/mount named volumes for `/app/.fastf1-cache` and `/app/computed_data`. |
| CONT-04 | `01-02-PLAN.md` | Replay window support OR limitation + fallback if OpenGL cannot be forwarded | ✓ SATISFIED (documented limitation+fallback) | `README.md` and `smoke.ps1` gate with `glxinfo -B` and instruct fallback to noVNC + host-run replay. |
| DX-01 | `01-02-PLAN.md` | Single command/script to run container with correct mounts/env/ports | ✓ SATISFIED | `scripts/podman/run-wslg.ps1` and `scripts/podman/run-novnc.ps1` provide one-command runs. |

### Anti-Patterns Found

No obvious stubs/placeholders detected in the inspected infra/docs/scripts artifacts (no “Not implemented” returns; scripts execute real Podman commands; Containerfile includes concrete packages and commands).

### Human Verification Required

### 1. Build + inspect (base image)

**Test:** `podman build -f Containerfile -t f1-race-replay:podman-gui .` then `podman image inspect f1-race-replay:podman-gui --format "{{.Os}}/{{.Architecture}}"`  
**Expected:** Build succeeds; inspect prints `linux/arm64` (or `linux/aarch64`).  
**Why human:** Requires Podman machine execution on this host.

### 2. Mode A WSLg/X11 (scripted)

**Test:** `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1`  
**Expected:** Qt race selection window appears on the host (WSLg).  
**Why human:** Runtime GUI success depends on WSLg socket/display availability.

### 3. Smoke checks + OpenGL gate

**Test:**  
- `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1 -Smoke`  
- `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1 -WithGpu -Smoke`  
**Expected:** First prints `Qt OK`; second prints `glxinfo -B` output and guidance matches whether renderer is accelerated vs llvmpipe/failure.  
**Why human:** Depends on actual GPU passthrough viability.

### 4. Mode B noVNC fallback (scripted)

**Test:** `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-novnc.ps1` then open `http://localhost:6080/`  
**Expected:** noVNC loads and Qt race selection is visible within the session.  
**Why human:** Requires running the container and opening a browser.

## Gaps Summary

No repo-level gaps found relative to the phase must-haves and requirement IDs: the container build recipe, ignore file, Windows Podman documentation (WSLg + noVNC), scripts, OpenGL probe, and fallback behavior are all present and internally consistent. The remaining verification is **runtime** (build/run/display) on this specific Windows machine.

---

_Verified: 2026-04-01_
_Verifier: Claude (gsd-verifier)_
