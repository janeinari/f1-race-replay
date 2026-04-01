# Project: F1 Race Replay (Containerized)

**Core Value:** Run the F1 Race Replay app reliably on this machine (and other dev machines) with a reproducible, containerized runtime.

## Goals
- Provide a repeatable way to run the app inside Podman on Windows.
- Include the **GUI race selection** flow (Qt / PySide6) as part of the containerized run.
- Keep host setup minimal and documented.

## Non-Goals (for this initial phase)
- Production distribution / installers
- Kubernetes / remote deployment
- Performance tuning beyond “works reliably”

## Key Decisions
| Decision | Status | Rationale |
|---------|--------|-----------|
| Prefer WSLg/X11 forwarding from Podman machine when possible | Proposed | Lowest friction if WSLg sockets are available in the VM. |
| Provide VNC/noVNC fallback if direct display forwarding is unreliable | Proposed | Works even when DISPLAY/WAYLAND aren’t configured; avoids GPU/GL constraints. |

