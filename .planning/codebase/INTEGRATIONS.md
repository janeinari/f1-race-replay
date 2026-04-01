# Integrations

## External data sources (F1)
- **FastF1** (`fastf1`)
  - **Purpose**: Loads F1 sessions, telemetry, track status, weather, schedules.
  - **Integration type**: Outbound HTTP requests performed by the FastF1 library to its upstream data sources (exact endpoints are encapsulated by the library; the repo does not hardcode F1 URLs).
  - **Local caching**: Uses FastF1 cache directory (default `.fastf1-cache/`, configurable via settings).

## Telemetry streaming (local integration)
- **Local TCP telemetry stream**
  - **Server**: `TelemetryStreamServer` in `src/services/stream.py`
  - **Client**: `TelemetryStreamClient` in `src/services/stream.py` (Qt `QThread` emitting signals)
  - **Host/port**: `localhost:9999`
  - **Protocol**: JSON messages delimited by newlines
  - **Consumers**: Insights windows (e.g. telemetry stream viewer, custom `PitWallWindow` implementations)

## Storage
- **Local filesystem**
  - **Computed telemetry cache**: `computed_data/*.pkl` (pickle) written by `src/f1_data.py`
  - **FastF1 cache**: `.fastf1-cache/` (downloaded upstream data)
  - **App settings**:
    - Windows: `%APPDATA%/F1RaceReplay/settings.json`
    - macOS/Linux: `~/.config/f1-race-replay/settings.json`

## Authentication & secrets
- **No first-party auth**: No login/identity provider integrations detected.
- **No API keys/secret env vars detected** in app code:
  - FastF1 usage appears unauthenticated from this repo’s perspective.
  - No `.env` / env-var configuration files found in-repo (beyond generic tooling templates under `.cursor` / `.github`).

## Logging / telemetry (observability)
- **Python stdlib logging**: `main.py` adjusts `fastf1` logger verbosity unless `--verbose` is provided.
- **No external telemetry/trace providers detected** (e.g., Sentry, OpenTelemetry exporters, Datadog).

## CI/CD and repository integrations
- **GitHub Actions**: No `.github/workflows/*.yml` workflows found (the `.github/` directory primarily contains agent/workflow docs for GSD tooling rather than CI pipelines).
- **Containers**: No `Dockerfile` / `docker-compose` detected.

## UI / OS integrations
- **Qt (PySide6)**: Native windowing/widgets; no OS-specific services beyond storing settings in standard per-user config paths.

