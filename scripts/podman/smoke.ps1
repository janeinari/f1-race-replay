param(
  [switch]$WithGpu
)

$ErrorActionPreference = "Stop"

$image = "f1-race-replay:podman-gui"

$baseArgs = @(
  "run", "--rm", "-it",
  "-e", "DISPLAY=:0",
  "-e", "XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir",
  "-e", "PULSE_SERVER=/mnt/wslg/PulseServer",
  "-v", "/tmp/.X11-unix:/tmp/.X11-unix",
  "-v", "/mnt/wslg:/mnt/wslg"
)

if ($WithGpu) {
  $baseArgs += @(
    "--device", "/dev/dxg",
    "-v", "/usr/lib/wsl:/usr/lib/wsl",
    "-e", "LD_LIBRARY_PATH=/usr/lib/wsl/lib"
  )
}

Write-Host "== Smoke: X11 + Qt ==" -ForegroundColor Cyan

& podman @baseArgs $image bash -lc "xdpyinfo >/dev/null && python -c `"from PySide6.QtWidgets import QApplication; import sys; app=QApplication(sys.argv); print('Qt OK')`""
if ($LASTEXITCODE -ne 0) {
  Write-Host "FAIL: X11 + Qt smoke checks failed." -ForegroundColor Red
  Write-Host "Next: try noVNC fallback: powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-novnc.ps1" -ForegroundColor Yellow
  exit $LASTEXITCODE
}

Write-Host "PASS: X11 connectivity + Qt import (Qt OK)" -ForegroundColor Green

if ($WithGpu) {
  Write-Host "== Smoke: OpenGL probe (glxinfo -B) ==" -ForegroundColor Cyan
  & podman @baseArgs $image bash -lc "glxinfo -B | sed -n '1,60p'"

  Write-Host ""
  Write-Host "If renderer shows llvmpipe or glxinfo fails, Arcade/OpenGL in-container may be slow/unusable." -ForegroundColor Yellow
  Write-Host "Fallback: use scripts/podman/run-novnc.ps1 for GUI selection; consider running replay natively on the host." -ForegroundColor Yellow
}

