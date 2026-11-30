# keycloak-oci

Pre-built **OCI 1.1** container image based on the official `quay.io/keycloak/keycloak` distribution, automatically kept up to date with the latest stable Keycloak release.

## Baked-in Build-Time Options (`kc.sh build`)

| Option | Value | Purpose |
|---|---|---|
| `KC_DB` | `postgres` | PostgreSQL JDBC driver & dialect |
| `KC_HTTP_RELATIVE_PATH` | `/auth` | Serves Keycloak under `/auth` |
| `KC_HEALTH_ENABLED` | `true` | Exposes `/auth/health/{live,ready,started}` on management port `9000` |
| `KC_METRICS_ENABLED` | `true` | Exposes `/auth/metrics` on management port `9000` |
| `KC_CACHE` | `ispn` | Infinispan distributed cache |
| `KC_CACHE_STACK` | `kubernetes` | Kubernetes DNS_PING discovery for multi-replica clusters |
| `KC_FEATURES` | `opentelemetry-metrics,opentelemetry-logs` | Enables OTel metrics & logs (`opentelemetry` tracing is enabled by default) |
| `KC_TRACING_ENABLED` | `true` | Enables OpenTelemetry tracing |
| `KC_TELEMETRY_METRICS_ENABLED` | `true` | Enables OpenTelemetry OTLP metrics export |
| `KC_TELEMETRY_LOGS_ENABLED` | `true` | Enables OpenTelemetry OTLP logs export |

## Automation & OCI 1.1 Publishing

The GitHub Actions workflow [`.github/workflows/release.yml`](.github/workflows/release.yml):
1. Runs daily at `03:00 UTC` (and on `push` to `main` or manual `workflow_dispatch`).
2. Resolves the latest non-prerelease tag from `keycloak/keycloak`.
3. Builds and pushes an **OCI 1.1** image (`oci-mediatypes=true`, `provenance=mode=max`, `sbom=true`) to `ghcr.io/taha2samy-3/keycloak-oci`.

## Bitnami Helm Chart Usage

See [`docs/bitnami-values.example.yaml`](docs/bitnami-values.example.yaml) for the required `command`, `args`, `extraEnvVars`, and health probe overrides.
