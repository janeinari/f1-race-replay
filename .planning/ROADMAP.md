# Roadmap: F1 Race Replay (Containerized)

## Overview

Make the app runnable inside Podman on this Windows machine with a repeatable build/run flow, including the Qt GUI race selection, and a practical strategy for the Arcade replay window depending on graphics forwarding feasibility.

## Phases

- [ ] **Phase 1: Podman GUI runtime** - Run the app inside Podman with GUI race selection available (WSLg/X11 or VNC fallback)

## Phase Details

### Phase 1: Podman GUI runtime
**Goal**: A documented, reproducible Podman image + run command that launches the app’s GUI race selection from inside the container on this Windows machine.
**Depends on**: Nothing (first phase)
**Requirements**: [CONT-01, CONT-02, CONT-03, CONT-04, CONT-05, DX-01]
**Success Criteria** (what must be TRUE):
  1. Developer can build the container image locally using Podman.
  2. Developer can launch the container and see the GUI race selection (Qt) from the host.
  3. App can download/load FastF1 data (or use cache mounts) when run in-container.
  4. Replay window is either usable in-container or limitations are documented with an alternate supported run mode.
  5. `README.md` includes “Podman (Windows)” instructions with troubleshooting.
**Plans**: TBD

Plans:
- [ ] 01-01: Add container image and documentation for GUI display strategies
- [ ] 01-02: Implement run scripts + cache mounts + sanity checks
- [ ] 01-03: Gap closure — make WSLg/X11 mode environment-aware (remote Podman machine) and route deterministically to noVNC when unsupported

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Podman GUI runtime | 0/TBD | Not started | - |

