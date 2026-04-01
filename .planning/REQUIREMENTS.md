# Requirements: F1 Race Replay (Containerized)

**Defined:** 2026-04-01
**Core Value:** Run the F1 Race Replay app reliably with a reproducible, containerized runtime

## v1 Requirements

### Container runtime

- [ ] **CONT-01**: Developer can build a Podman image for the app on Windows using the existing Podman machine.
- [ ] **CONT-02**: Developer can run the app inside Podman with internet access and persistent caches mounted to the host.
- [ ] **CONT-03**: Container run exposes the app’s **Qt GUI race selection** to the user (either via WSLg/X11 forwarding or a documented VNC/noVNC fallback).
- [ ] **CONT-04**: Container run supports the replay window (Arcade) **or** documents a supported limitation and provides a usable fallback (e.g., CLI selection + viewer mode) if OpenGL cannot be forwarded.
- [ ] **CONT-05**: `README.md` documents the supported “run in Podman” paths and troubleshooting steps.

### Developer ergonomics

- [ ] **DX-01**: Provide a single command (or small script) to run the container with the correct mounts/env/ports for the chosen display strategy.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Cross-platform container story beyond Windows + Podman machine | Keep Phase 1 focused and shippable |
| Publishing images to a registry | Not needed for local development |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| CONT-01 | Phase 1 | Pending |
| CONT-02 | Phase 1 | Pending |
| CONT-03 | Phase 1 | Pending |
| CONT-04 | Phase 1 | Pending |
| CONT-05 | Phase 1 | Pending |
| DX-01 | Phase 1 | Pending |

**Coverage:**
- v1 requirements: 6 total
- Mapped to phases: 6
- Unmapped: 0 ✓

---
*Requirements defined: 2026-04-01*
*Last updated: 2026-04-01 after initial definition*

