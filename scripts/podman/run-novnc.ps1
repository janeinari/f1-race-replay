param(
  [switch]$Build
)

$ErrorActionPreference = "Stop"

$image = "f1-race-replay:podman-novnc"

$hasImage = $false
& podman image exists $image | Out-Null
if ($LASTEXITCODE -eq 0) { $hasImage = $true }

if ($Build -or -not $hasImage) {
  Write-Host "Building noVNC image target..." -ForegroundColor Cyan
  podman build -f Containerfile --target novnc -t $image .
}

podman volume create f1rr-fastf1-cache | Out-Null
podman volume create f1rr-computed-data | Out-Null

$mounts = @(
  "--mount", "type=volume,src=f1rr-fastf1-cache,dst=/app/.fastf1-cache",
  "--mount", "type=volume,src=f1rr-computed-data,dst=/app/computed_data"
)

Write-Host "Starting noVNC. Open http://localhost:6080/" -ForegroundColor Green

& podman run --rm -it `
  -p 6080:6080 `
  @mounts `
  $image

