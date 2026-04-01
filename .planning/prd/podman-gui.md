# PRD: Run F1 Race Replay in Podman (Windows) with GUI

## Objective

Determine whether it’s possible to run the **F1 Race Replay** app fully inside the local Podman environment on this computer (Podman machine on WSL2), including the **Qt GUI race selection**, and create an implementation plan to support it.

## Target environment (this machine)

- Windows host running Podman client
- Podman machine: WSL2-based Linux VM (Fedora)
- GUI requirement: Host user must be able to interact with the app’s **Qt race selection** window launched from within the container

## Requirements (locked decisions)

### Container build + run
- Build a Podman image for the app (Python 3.11+)
- Provide a run command (or script) that:
  - mounts persistent cache directories (FastF1 cache + `computed_data/`)
  - exposes any required ports (telemetry stream + VNC/noVNC if used)
  - sets all env vars required for GUI display strategy

### GUI display strategies
Support at least one of the following:

1) **Direct GUI forwarding (preferred when available)**
   - Use WSLg/X11 forwarding from the Podman machine VM to Windows
   - Container uses X11 socket from the VM
   - Qt GUI (PySide6) must render on the host

2) **VNC/noVNC fallback**
   - Container runs its own virtual display server and serves a desktop/app view
   - Host connects via browser (no extra X server required)

### Arcade replay window
- Aim for the replay window (Arcade/OpenGL) to work in-container via the same display approach
- If OpenGL forwarding is unreliable or not feasible, document supported limitations and provide an alternate “supported” path (e.g., CLI selection + viewer mode, or “GUI selection works but replay must be run natively”)

### Documentation
- Add Podman instructions to `README.md`:
  - build + run
  - choosing between display strategies
  - troubleshooting checklist

## Acceptance criteria
- A developer can follow README instructions and get:
  - GUI race selection visible and interactive
  - Session can be loaded (FastF1 download or cache hit)
- Plan includes verification steps (commands and expected outputs) for:
  - Podman environment readiness
  - GUI display readiness
  - app startup in container

