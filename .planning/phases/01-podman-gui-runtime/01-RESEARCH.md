# Phase 01: podman-gui-runtime - Research

**Researched:** 2026-04-01  
**Domain:** Podman-on-Windows (WSL2) + WSLg GUI forwarding; Qt (PySide6) + OpenGL (Arcade) in containers  
**Confidence:** MEDIUM

## User Constraints (from CONTEXT.md)

No phase `*-CONTEXT.md` found in `.planning/phases/01-podman-gui-runtime` at research time.

## Project Constraints (from .cursor/rules/)

No `.cursor/rules/` directory found at research time.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CONT-01 | Developer can build a Podman image for the app on Windows using the existing Podman machine. | Use a Linux/arm64-compatible base image; keep Dockerfile build steps deterministic; confirm Podman 5.8.1 + WSL machine is running. |
| CONT-02 | Developer can run the app inside Podman with internet access and persistent caches mounted to the host. | Bind-mount `.fastf1-cache/` and `computed_data/` as persistent volumes; ensure outbound network works (default). |
| CONT-03 | Container run exposes the app’s Qt GUI race selection to the user (either via WSLg/X11 forwarding or a documented VNC/noVNC fallback). | WSLg X11/Wayland mount + env pass-through patterns; noVNC stack fallback reference. |
| CONT-04 | Container run supports the replay window (Arcade) or documents a supported limitation and provides a usable fallback if OpenGL cannot be forwarded. | WSLg vGPU passthrough guidance (`/dev/dxg`, `/usr/lib/wsl`, `LD_LIBRARY_PATH`) + known pitfalls; fallback strategies (software rendering, VNC, or host-run viewer). |
| CONT-05 | `README.md` documents the supported “run in Podman” paths and troubleshooting steps. | Enumerated troubleshooting checklist (display socket mounts, env vars, vGPU device, arch/wheels). |
| DX-01 | Provide a single command (or small script) to run the container with the correct mounts/env/ports for the chosen display strategy. | Provide canonical `podman run` recipes for (A) WSLg X11, (B) WSLg vGPU, (C) noVNC. |

</phase_requirements>

## Summary

Running the **Qt (PySide6) GUI** from a container inside the existing **Podman WSL machine** is feasible on this machine by using **WSLg sockets + environment variables**, because the machine has the required host-side integration points: `/mnt/wslg`, `/tmp/.X11-unix`, `/dev/dxg`, and `/usr/lib/wsl`. However, the interactive `podman machine ssh` shell does **not** set `DISPLAY`, `WAYLAND_DISPLAY`, `XDG_RUNTIME_DIR`, or `PULSE_SERVER` by default, so the runtime wrapper must set them explicitly for container runs.

Running the **Arcade replay window (OpenGL)** from the container is *plausible but not guaranteed* and is the main risk area. WSLg provides a documented path for containerized apps to use the WSL2 vGPU via `/dev/dxg` plus `/usr/lib/wsl` and `LD_LIBRARY_PATH=/usr/lib/wsl/lib`. This should be attempted first with a minimal OpenGL probe (e.g., `glxinfo -B`) from the same container environment. If OpenGL acceleration is unavailable or unstable, the phase should ship with a supported fallback: **(1) noVNC desktop inside container** (works broadly but may be slower and may still be software-rendered), and/or **(2) a documented “Qt GUI in container + run Arcade viewer on host” split-mode**.

**Primary recommendation:** Implement **two supported run modes**: (A) **WSLg native GUI** (X11 or Wayland) as the default, and (B) **noVNC fallback** for when sockets/vGPU are problematic; explicitly gate “Arcade in-container” behind a quick OpenGL self-check.

## Standard Stack

### Core
| Component | Version (observed/target) | Purpose | Why Standard |
|---------|---------|---------|---------|
| Podman (Windows client) | 5.8.1 (observed) | Container build/run | Current local runtime. |
| Podman machine (WSL) | `podman-machine-default` (observed), arch `aarch64` | Linux environment where containers run | Where WSLg resources are visible. |
| WSL / WSLg | WSL 2.6.3.0; WSLg 1.0.71 (observed) | Host display/audio integration | Standard Microsoft-supported GUI path for WSL2. |
| Python | 3.11+ (project requirement) | App runtime | Matches repo’s stated requirement. |
| PySide6 | from `requirements.txt` | Qt GUI | Needed for race selection and insight windows. |
| Arcade | from `requirements.txt` | Replay visualization (OpenGL) | Core replay window. |

### Supporting
| Component | Purpose | When to Use |
|---------|---------|-------------|
| WSLg container mounts + env | X11/Wayland/Pulse connectivity | Default GUI run mode |
| WSLg vGPU passthrough (`/dev/dxg`, `/usr/lib/wsl`) | Accelerated OpenGL in containers | Needed for acceptable Arcade performance |
| VNC + noVNC + lightweight WM | Remote GUI fallback | When WSLg socket wiring is unreliable |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| WSLg sockets | VNC/noVNC | More moving parts, but more predictable across host setups |
| In-container Arcade | Host-run Arcade (`python main.py --viewer ...`) | Split runtime, but avoids GPU/GL container pitfalls |

## Architecture Patterns

### Pattern: WSLg-native GUI container (X11/Wayland/Pulse)
**What:** Bind-mount WSLg sockets and pass WSLg environment variables into the container.  
**When to use:** Preferred default when WSLg integration is healthy.  
**Example (conceptual `podman run`):**

```bash
# Required for X11 + (optionally) Wayland/Pulse:
# - mount /tmp/.X11-unix and /mnt/wslg
# - set DISPLAY, WAYLAND_DISPLAY, XDG_RUNTIME_DIR, PULSE_SERVER (explicitly!)
podman run --rm -it ^
  -v /tmp/.X11-unix:/tmp/.X11-unix ^
  -v /mnt/wslg:/mnt/wslg ^
  -e DISPLAY=:0 ^
  -e WAYLAND_DISPLAY=wayland-0 ^
  -e XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir ^
  -e PULSE_SERVER=/mnt/wslg/PulseServer ^
  <image> python main.py
```

**Notes:**
- WSLg documents the general mount/env requirements for containerized GUI apps. It uses Docker in examples, but the same principles apply to Podman because it’s just mounts/env in the OCI runtime.  
  Source (HIGH): `https://raw.githubusercontent.com/microsoft/wslg/main/samples/container/Containers.md`
- On this machine, `/tmp/.X11-unix` and `/mnt/wslg` exist in the Podman machine, but the WSLg env vars are unset by default (observed via `podman machine ssh`), so the wrapper script must set them.

### Pattern: vGPU-enabled container for OpenGL (Arcade)
**What:** Add WSL2 vGPU passthrough so OpenGL apps can use GPU acceleration.  
**When to use:** When Arcade must run in-container with reasonable performance.  
**Example (conceptual):**

```bash
podman run --rm -it ^
  -v /tmp/.X11-unix:/tmp/.X11-unix ^
  -v /mnt/wslg:/mnt/wslg ^
  -v /usr/lib/wsl:/usr/lib/wsl ^
  --device /dev/dxg ^
  -e LD_LIBRARY_PATH=/usr/lib/wsl/lib ^
  -e DISPLAY=:0 ^
  <image> glxinfo -B
```

**Notes:**
- WSLg’s documented vGPU requirements for containers: share `/dev/dxg`, mount `/usr/lib/wsl`, set `LD_LIBRARY_PATH=/usr/lib/wsl/lib`.  
  Source (HIGH): `https://raw.githubusercontent.com/microsoft/wslg/main/samples/container/Containers.md`
- This machine’s Podman WSL VM has `/dev/dxg` and `/usr/lib/wsl` (observed), but does **not** have `/dev/dri` (observed). For OpenGL, WSLg’s guidance does not require `/dev/dri` (it *does* for VA-API video acceleration).

### Pattern: noVNC fallback desktop inside container
**What:** Run an X server inside the container (Xvfb or real Xorg), a window manager (Fluxbox/Xfce), a VNC server (TigerVNC), and expose a web client (noVNC via websockify).  
**When to use:** When WSLg sockets or GPU acceleration are unreliable, but “GUI is required”.  
**Tradeoffs:** Higher CPU/memory, potentially software rendering; easiest “it shows up” path via browser.

## Don’t Hand-Roll

| Problem | Don’t Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| X11/Wayland forwarding | Custom socket copying scripts as primary strategy | WSLg’s documented mounts/env as baseline | Avoid subtle socket path and runtime-dir mismatches. |
| GPU enablement | Ad-hoc device guessing | WSLg vGPU recipe (`/dev/dxg`, `/usr/lib/wsl`, `LD_LIBRARY_PATH`) | Correctness depends on WSL’s integration details. |
| noVNC plumbing | Custom websocket proxy | Standard noVNC + websockify | Many edge cases already solved. |

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Podman | build/run | ✓ | 5.8.1 | — |
| Podman machine (WSL) | container host | ✓ | running; arch `aarch64` | — |
| WSLg sockets | GUI via WSLg | ✓ | `/mnt/wslg`, `/tmp/.X11-unix` exist | noVNC |
| vGPU device | accelerated OpenGL | ✓ | `/dev/dxg` exists | software rendering (Mesa/llvmpipe) or host-run Arcade |
| `/usr/lib/wsl` | vGPU libraries | ✓ | exists | software rendering |

**Missing dependencies with no fallback:** None identified.  
**Missing dependencies with fallback:** `/dev/dri` absent in VM (only blocks VA-API video acceleration; not required for Qt GUI).

## Common Pitfalls

### Pitfall: “Can’t open display” from container
**What goes wrong:** Qt apps fail to start with xcb/QPA plugin errors or X11 connection errors.  
**Why it happens:** Missing X11 socket mount or wrong `DISPLAY`; in WSLg, the X11 socket path can be confusing.  
**How to avoid:**
- Mount **exactly** `/tmp/.X11-unix:/tmp/.X11-unix` and ensure `/tmp/.X11-unix/X0` exists in the *Podman machine*.
- Explicitly set `DISPLAY=:0` (don’t rely on shell env).  
**Sources:**
- WSLg Containers guide (HIGH): `https://raw.githubusercontent.com/microsoft/wslg/main/samples/container/Containers.md`
- WSLg issue clarifying mount pitfalls (MEDIUM): `https://github.com/microsoft/wslg/issues/952`

### Pitfall: Qt “xcb platform plugin” dependency errors
**What goes wrong:** Qt prints errors like missing `libxcb-cursor0` / xcb deps and exits.  
**Why it happens:** Minimal base images omit X11/XCB libraries required by Qt’s xcb platform plugin.  
**How to avoid:** Install the standard xcb dependency set (or use a fuller base image).  
**Source (HIGH):** Qt 6.11 Linux requirements list xcb deps including `libxcb-cursor0`.  
`https://doc.qt.io/qt-6/linux-requirements.html`

### Pitfall: Arcade/OpenGL falls back to software rendering (slow) or fails to create context
**What goes wrong:** `glxinfo` shows llvmpipe/software; Arcade may be unusably slow or crash creating GL context.  
**Why it happens:** vGPU passthrough not configured (missing `/dev/dxg` mapping, missing `/usr/lib/wsl` mount, missing `LD_LIBRARY_PATH`).  
**How to avoid:** Use WSLg’s vGPU recipe and add a “GL self-check” step in the run script (run `glxinfo -B` and fail fast with a helpful message).  
**Source (HIGH):** `https://raw.githubusercontent.com/microsoft/wslg/main/samples/container/Containers.md`

## Container Base Image + System Packages (linux/arm64)

**Constraint:** The Podman machine reports `aarch64`, so images must be `linux/arm64` compatible and Python deps must have `manylinux aarch64` wheels (or be buildable).

### Recommended base image (prescriptive)
- **Default:** `python:3.11-bookworm` (or `python:3.11-slim-bookworm` if willing to install more OS libs)

### Minimum OS packages to budget for (X11-focused; adjust per base distro)
**Qt/PySide6 runtime XCB deps:** the Qt docs list the canonical xcb plugin dependency set; ensure at least the runtime equivalents are present, notably:
- `libxcb-cursor0` (required for Qt xcb plugin) plus `libxcb-*`, `libxkbcommon*`, `libx11*`, font libs.
Source (HIGH): `https://doc.qt.io/qt-6/linux-requirements.html`

**Wayland runtime deps (optional):**
- `libwayland-client0` / `libwayland-egl1-mesa`, `libxkbcommon0` (exact package names vary)
Source (HIGH): `https://doc.qt.io/qt-6/wayland-requirements.html`

**OpenGL/Mesa tooling for self-check:**
- `mesa-utils` (for `glxinfo`)
Source (HIGH): WSLg container sample uses `mesa-utils` for `glxinfo`.  
`https://raw.githubusercontent.com/microsoft/wslg/main/samples/container/Containers.md`

## Volumes, Caches, Ports

### Recommended mounts
- **Repo code**: mount workspace into container (e.g., `/app`) and run from there.
- **FastF1 cache**: bind-mount repo `.fastf1-cache/` to keep downloads persistent across runs.
- **Computed telemetry cache**: bind-mount `computed_data/` for persisted `.pkl` files.
- **Settings**: the app writes a user settings file under `~/.config/...` (Linux) when in-container; consider a dedicated volume (e.g., mount a host folder to `/root/.config/f1-race-replay/` or set `HOME` to a mounted path).

### Port 9999 (telemetry stream)
- If **all** GUI processes (Arcade + Qt insight windows) run **in the same container**, you typically don’t need to publish `9999` to the host.
- If you want to attach a host-run viewer/client, publish: `-p 9999:9999` and ensure the server binds `0.0.0.0` (today it uses `localhost` in architecture notes, so host access may require a code/config change in a later phase).

## Validation Architecture

No test framework/config detected in repo (no `pytest.ini`, no `pyproject.toml`, and no test files found by simple globbing). This phase is containerization-centric, so validation should be **smoke checks** executed by the run scripts rather than unit tests.

### Smoke checks to bake into DX-01 run script
- **Qt GUI smoke**: run `python -c "from PySide6.QtWidgets import QApplication; import sys; app=QApplication(sys.argv); print('Qt OK')"` with WSLg display wiring.
- **X11 connectivity**: optional `xclock` in a debug image or `xdpyinfo` if installed.
- **OpenGL self-check**: `glxinfo -B` (fail fast if it cannot connect or reports clearly broken configuration).
- **Network smoke**: `python -c "import fastf1; print('fastf1 import ok')"` and/or one small session metadata fetch if acceptable.

### Wave 0 gaps
- [ ] Add a runnable “container smoke check” command (script) and document expected output.
- [ ] Decide which run modes are officially supported: (A) WSLg-only, (B) WSLg + vGPU, (C) noVNC fallback.

## Open Questions

1. **What exact env values should the run script use for Wayland?**
   - What we know: WSLg expects `WAYLAND_DISPLAY` and `XDG_RUNTIME_DIR`, and the sockets live under `/mnt/wslg`. (HIGH source)
   - What’s unclear: The correct `XDG_RUNTIME_DIR` value inside this Podman machine for Wayland clients (common patterns include `/mnt/wslg/runtime-dir`).
   - Recommendation: Prefer X11 (`DISPLAY=:0`) first; add Wayland as an optional mode discovered dynamically (probe for `/mnt/wslg/runtime-dir/wayland-0`).

2. **Will Arcade get hardware-accelerated OpenGL in-container on this machine?**
   - What we know: `/dev/dxg` and `/usr/lib/wsl` exist in the VM; WSLg documents how to enable vGPU for OpenGL in containers.
   - What’s unclear: Whether Arcade’s OpenGL stack + Mesa in the chosen base image will actually use vGPU vs software.
   - Recommendation: Gate in-container Arcade support on the `glxinfo -B` self-check and document fallback paths.

## Sources

### Primary (HIGH confidence)
- WSLg containerization guide (mounts/env + vGPU): `https://raw.githubusercontent.com/microsoft/wslg/main/samples/container/Containers.md`
- Qt 6.11 Linux requirements (xcb deps, incl. `libxcb-cursor0`): `https://doc.qt.io/qt-6/linux-requirements.html`
- Qt 6.11 Wayland requirements: `https://doc.qt.io/qt-6/wayland-requirements.html`

### Secondary (MEDIUM confidence)
- WSLg issue discussing X11 socket mount confusion: `https://github.com/microsoft/wslg/issues/952`
- WSL issue referencing the WSLg vGPU guide for containers: `https://github.com/microsoft/WSL/issues/11846`

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — versions observed locally for Podman/WSL; app stack documented in repo.
- Architecture: MEDIUM — WSLg provides authoritative container recipes, but Podman-machine specifics for Wayland env values and Arcade OpenGL success still need smoke validation.
- Pitfalls: MEDIUM — documented by Qt/WSLg sources + common failure modes; final troubleshooting list should be refined during implementation.

**Research date:** 2026-04-01  
**Valid until:** 2026-05-01 (WSL/WSLg and container recipes can drift with Windows updates)

