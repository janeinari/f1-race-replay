---
phase: 1
slug: podman-gui-runtime
status: draft
nyquist_compliant: true
wave_0_complete: true
created: 2026-04-01
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | none — validation via scripted smoke checks + manual GUI verification |
| **Config file** | none |
| **Quick run command** | `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1 -Smoke` |
| **Full suite command** | `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1 -WithGpu -Smoke` |
| **Estimated runtime** | ~30–90 seconds (depends on container cold start) |

---

## Sampling Rate

- **After every task commit:** Run `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1 -Smoke` (once scripts exist; Wave 1 may need ad-hoc equivalent commands)
- **After every plan wave:** Run `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-wslg.ps1 -WithGpu -Smoke`
- **Before `/gsd-verify-work`:** Smoke checks green + manual GUI checks performed
- **Max feedback latency:** 120 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 01-01-01 | 01 | 1 | CONT-01 | smoke | `podman build -f Containerfile -t f1-race-replay:podman-gui .` | ✅ (this task) | ⬜ pending |
| 01-01-02 | 01 | 1 | CONT-03, CONT-05 | doc + smoke | `rg -n \"Podman \\(Windows\\)|WSLg|DISPLAY=:0|glxinfo -B\" README.md` | ✅ (this task) | ⬜ pending |
| 01-02-01 | 02 | 2 | CONT-02, DX-01 | smoke | `powershell -File scripts/podman/run-wslg.ps1 -Smoke` | ✅ (Plan 02 Task 1+3) | ⬜ pending |
| 01-02-02 | 02 | 2 | CONT-03 | manual + smoke | open `http://localhost:6080/` after `run-novnc.ps1` | ✅ (Plan 02 Task 2) | ⬜ pending |
| 01-02-03 | 02 | 2 | CONT-04 | smoke + manual | `powershell -File scripts/podman/run-wslg.ps1 -WithGpu -Smoke` | ✅ (Plan 02 Task 1+3) | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Prerequisites (created within Phase 1 plans)

- `scripts/podman/run-wslg.ps1` — created in Plan `01-02` Task 1; used by smoke checks
- `scripts/podman/smoke.ps1` — created in Plan `01-02` Task 3; used by smoke checks

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Qt race selection window is visible and interactive (WSLg/X11 mode) | CONT-03 | GUI rendering/user interaction | Run the WSLg/X11 command from README, confirm the `RaceSelectionWindow` is visible and selectable |
| Qt race selection window is visible and interactive (noVNC mode) | CONT-03 | GUI rendering/user interaction | Run `scripts/podman/run-novnc.ps1`, open `http://localhost:6080/`, confirm the race selection window appears and responds |
| Arcade replay window is usable, OR fallback is documented and usable | CONT-04 | OpenGL behavior varies by machine | Run OpenGL probe; if it fails or is software-only, confirm README + scripts route to supported fallback (noVNC selection + host-run replay) |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Prerequisites exist and are referenced consistently by README + scripts
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** pending

