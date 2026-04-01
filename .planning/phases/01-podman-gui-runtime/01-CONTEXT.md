# Phase 1: Podman GUI runtime - Context

**Gathered:** 2026-04-01  
**Status:** Ready for planning  
**Source:** PRD (./.planning/prd/podman-gui.md)

<domain>
## Phase Boundary

This phase delivers a **reproducible Podman build + run workflow** for this repo on **Windows + Podman machine (WSL2)** that can launch the app from inside the container with:
- **Qt GUI race selection visible to the user** (primary requirement)
- A practical strategy for the **Arcade replay window** (works if possible; otherwise documented fallback)

</domain>

<decisions>
## Implementation Decisions

### Display strategy support
- Provide **two supported modes**:
  1) **WSLg/X11 forwarding mode** (preferred when it works on this machine)
  2) **noVNC fallback mode** (browser-based GUI access)

### Verification-first approach
- The run workflow must include **smoke checks** for display + OpenGL support (e.g. `xdpyinfo` / `glxinfo -B`) and clear failure messages that route users to the fallback mode.

### Persistent caches
- Podman runs must mount:
  - FastF1 cache directory (project-local or user-defined)
  - `computed_data/` directory

### Compatibility constraints
- Target container architecture is **linux/arm64** (Podman machine reports `aarch64`).
- Base image and dependency installation must work for linux/arm64.

### Telemetry stream expectations
- Default behavior is “all processes in the same container namespace can reach `localhost:9999`”.
- If the docs propose running insights windows outside the container, the plan must include a port publishing strategy and any needed hostnames.

### Documentation requirements
- `README.md` must include a Podman section with both modes + troubleshooting.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### App architecture
- `.planning/codebase/STACK.md` — key frameworks (PySide6, Arcade), entrypoints, caches, ports
- `.planning/codebase/ARCHITECTURE.md` — how GUI selection and replay processes are wired

### Podman/WSLg environment (this machine)
- `podman info` output indicates Podman client is remote to WSL2 Podman machine (Fedora), and `/mnt/wslg` exists in the VM (WSLg present) even though `DISPLAY` is not auto-set in shell.

</canonical_refs>

<specifics>
## Specific Ideas

- Prefer **X11 forwarding first** (`DISPLAY=:0` + bind-mount X11 socket) because it’s simpler to reason about from a container.
- Provide **noVNC** as a “works anywhere” fallback for Qt GUI.

</specifics>

<deferred>
## Deferred Ideas

None — Phase 1 scope is focused on “run in Podman with GUI selection”.

</deferred>

---

*Phase: 01-podman-gui-runtime*  
*Context gathered: 2026-04-01 via PRD*

