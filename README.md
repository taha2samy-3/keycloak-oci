# keycloak-oci (Wolfi OS + Eclipse Temurin 21)

Hardened **OCI 1.1** Keycloak image built on **Wolfi OS** (`cgr.dev/chainguard/wolfi-base`) + **Eclipse Temurin 21 JRE** + official Keycloak distribution, automatically updated daily for security patches across all three layers.

## Baked-in Build-Time Options (`kc.sh build`)

| Option | Value | Purpose |
|---|---|---|
| `KC_DB` | `postgres` | PostgreSQL JDBC driver & dialect |
| `KC_HTTP_RELATIVE_PATH` | `/auth` | Serves Keycloak under `/auth` |
| `KC_HEALTH_ENABLED` | `true` | Exposes `/auth/health/{live,ready,started}` on port `9000` |
| `KC_METRICS_ENABLED` | `true` | Exposes `/auth/metrics` on port `9000` |
| `KC_CACHE` | `ispn` | Infinispan distributed cache |
| `KC_CACHE_STACK` | `kubernetes` | Kubernetes DNS_PING discovery for multi-replica clusters |
| `KC_FEATURES` | `opentelemetry-metrics,opentelemetry-logs` | Enables OTel metrics & logs (`opentelemetry` tracing is enabled by default) |
| `KC_TRACING_ENABLED` | `true` | Enables OpenTelemetry tracing |
| `KC_TELEMETRY_METRICS_ENABLED` | `true` | Enables OpenTelemetry OTLP metrics export |
| `KC_TELEMETRY_LOGS_ENABLED` | `true` | Enables OpenTelemetry OTLP logs export |

## Continuous Security Updates & OCI 1.1

The GitHub Actions workflow [`.github/workflows/release.yml`](.github/workflows/release.yml) runs daily at `03:00 UTC` and checks:
1. **Keycloak** latest stable release + SHA-1 verification.
2. **Eclipse Temurin 21 JRE** latest release from Adoptium API + SHA-256 verification.
3. **Wolfi OS** (`cgr.dev/chainguard/wolfi-base`) latest digest + fresh `apk` packages.

Whenever any of the three updates, CI updates `Dockerfile`, runs a **Trivy** (`CRITICAL,HIGH`) scan, and publishes an **OCI 1.1** image (`oci-mediatypes=true`, `provenance=mode=max`, `sbom=true`) to `ghcr.io/taha2samy-3/keycloak-oci`.

## Bitnami Helm Chart Usage

See [`docs/bitnami-values.example.yaml`](docs/bitnami-values.example.yaml) for the required `command`, `args`, `extraEnvVars`, and health probe overrides.
