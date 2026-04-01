param(
  [switch]$Smoke,
  [switch]$WithGpu,
  [string[]]$Args
)

$ErrorActionPreference = "Stop"

$image = "f1-race-replay:podman-gui"

if ($Smoke) {
  & (Join-Path $PSScriptRoot "smoke.ps1") -WithGpu:$WithGpu
  if ($LASTEXITCODE -eq 42) {
    Write-Host ""
    Write-Host "UNSUPPORTED: WSLg/X11 cannot work with the current remote Podman machine environment." -ForegroundColor Yellow
    Write-Host "Use noVNC fallback instead:" -ForegroundColor Yellow
    Write-Host "  powershell -NoProfile -ExecutionPolicy Bypass -File scripts/podman/run-novnc.ps1" -ForegroundColor Yellow
  }
  exit $LASTEXITCODE
}

podman volume create f1rr-fastf1-cache | Out-Null
podman volume create f1rr-computed-data | Out-Null

$mounts = @(
  "--mount", "type=volume,src=f1rr-fastf1-cache,dst=/app/.fastf1-cache",
  "--mount", "type=volume,src=f1rr-computed-data,dst=/app/computed_data"
)

if ($env:F1RR_FASTF1_CACHE) {
  $mounts = $mounts | Where-Object { $_ -notmatch "f1rr-fastf1-cache" }
  $mounts += @("--mount", "type=bind,src=$($env:F1RR_FASTF1_CACHE),dst=/app/.fastf1-cache")
}
if ($env:F1RR_COMPUTED_DATA) {
  $mounts = $mounts | Where-Object { $_ -notmatch "f1rr-computed-data" }
  $mounts += @("--mount", "type=bind,src=$($env:F1RR_COMPUTED_DATA),dst=/app/computed_data")
}

$baseArgs = @(
  "run", "--rm", "-it",
  "-e", "DISPLAY=:0",
  "-e", "XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir",
  "-e", "WAYLAND_DISPLAY=wayland-0",
  "-e", "PULSE_SERVER=/mnt/wslg/PulseServer",
  "-v", "/tmp/.X11-unix:/tmp/.X11-unix",
  "-v", "/mnt/wslg:/mnt/wslg"
) + $mounts

if ($WithGpu) {
  $baseArgs += @(
    "--device", "/dev/dxg",
    "-v", "/usr/lib/wsl:/usr/lib/wsl",
    "-e", "LD_LIBRARY_PATH=/usr/lib/wsl/lib"
  )
}

$cmd = @("python", "main.py") + ($Args | ForEach-Object { "$_" })

& podman @baseArgs $image @cmd

