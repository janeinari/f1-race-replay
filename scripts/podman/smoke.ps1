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

Write-Host "== Smoke: WSLg/X11 preflight (remote Podman machine) ==" -ForegroundColor Cyan

$preflight = @'
set -e
echo "DISPLAY=${DISPLAY:-<unset>}"
echo "XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-<unset>}"
echo
echo "[check] /mnt/wslg"
if [ -d /mnt/wslg ]; then
  echo "OK: /mnt/wslg exists"
  ls -la /mnt/wslg 2>/dev/null | head -n 25 || true
else
  echo "MISSING: /mnt/wslg"
fi
echo
echo "[check] /mnt/wslg/runtime-dir"
if [ -d /mnt/wslg/runtime-dir ]; then
  echo "OK: /mnt/wslg/runtime-dir exists"
  ls -la /mnt/wslg/runtime-dir 2>/dev/null | head -n 25 || true
else
  echo "MISSING: /mnt/wslg/runtime-dir"
fi
echo
echo "[check] /tmp/.X11-unix and X0"
if [ -d /tmp/.X11-unix ]; then
  echo "OK: /tmp/.X11-unix exists"
  ls -la /tmp/.X11-unix 2>/dev/null || true
else
  echo "MISSING: /tmp/.X11-unix"
fi
if [ -S /tmp/.X11-unix/X0 ]; then
  echo "OK: /tmp/.X11-unix/X0 socket exists"
else
  echo "MISSING: /tmp/.X11-unix/X0 socket"
fi
echo
if [ ! -d /mnt/wslg ] || [ ! -S /tmp/.X11-unix/X0 ]; then
  echo "UNSUPPORTED: WSLg/X11 sockets not present on the Podman machine environment"
  echo "Reason: bind mounts like /mnt/wslg and /tmp/.X11-unix are evaluated on the Podman machine (remote), not on Windows."
  echo "Fallback: powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-novnc.ps1"
  exit 42
fi
'@

$preflightLf = $preflight.Replace("`r`n","`n").Replace("`r","`n")
& podman @baseArgs $image bash -lc $preflightLf
if ($LASTEXITCODE -eq 42) {
  exit 42
}
if ($LASTEXITCODE -ne 0) {
  Write-Host "FAIL: preflight checks errored." -ForegroundColor Red
  exit $LASTEXITCODE
}

Write-Host "== Smoke: X11 + Qt ==" -ForegroundColor Cyan

& podman @baseArgs $image bash -lc "xdpyinfo >/dev/null"
if ($LASTEXITCODE -ne 0) {
  Write-Host "UNSUPPORTED: X11 server not reachable at DISPLAY=:0 from this remote Podman machine environment." -ForegroundColor Yellow
  Write-Host "Reason: even if sockets are present, the Podman machine may not be wired to an X server at :0." -ForegroundColor Yellow
  Write-Host "Fallback: powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-novnc.ps1" -ForegroundColor Yellow
  exit 42
}

& podman @baseArgs $image bash -lc "python -c `"from PySide6.QtWidgets import QApplication; import sys; app=QApplication(sys.argv); print('Qt OK')`""
if ($LASTEXITCODE -ne 0) {
  Write-Host "FAIL: Qt import check failed (PySide6/QT runtime)." -ForegroundColor Red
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

