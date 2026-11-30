# syntax=docker/dockerfile:1

ARG KEYCLOAK_VERSION=26.8.2

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION} AS builder

# Database & HTTP path (build-time)
ENV KC_DB=postgres \
    KC_HTTP_RELATIVE_PATH=/auth

# Health & Prometheus metrics endpoints (build-time)
ENV KC_HEALTH_ENABLED=true \
    KC_METRICS_ENABLED=true

# Clustering cache stack for Kubernetes multi-replica deployments (build-time)
ENV KC_CACHE=ispn \
    KC_CACHE_STACK=kubernetes

# OpenTelemetry: tracing is enabled by default; enable OTel metrics & logs features
ENV KC_FEATURES=opentelemetry-metrics,opentelemetry-logs \
    KC_TRACING_ENABLED=true \
    KC_TELEMETRY_METRICS_ENABLED=true \
    KC_TELEMETRY_LOGS_ENABLED=true

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION}

ARG KEYCLOAK_VERSION=26.8.2
LABEL org.opencontainers.image.title="Keycloak OCI (Hardened Build-Time Optimized)" \
      org.opencontainers.image.description="Official Keycloak image pre-built with PostgreSQL, Health, Kubernetes Infinispan cache, and OpenTelemetry (Traces, Metrics, Logs)" \
      org.opencontainers.image.version="${KEYCLOAK_VERSION}" \
      org.opencontainers.image.source="https://github.com/taha2samy-3/keycloak-oci"

COPY --from=builder /opt/keycloak/ /opt/keycloak/

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start", "--optimized"]
