# syntax=docker/dockerfile:1

ARG WOLFI_BASE_IMAGE=cgr.dev/chainguard/wolfi-base@sha256:cc7d4006ee760d035bbfb8475cabbed324d2ee400bfce8972742a318608d31fd
ARG KEYCLOAK_VERSION=26.8.2
ARG KEYCLOAK_SHA1=7918de2786c7db466152128bea350becbd40a58f
ARG JRE_VERSION=21.0.13.1+2
ARG JRE_URL=https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jre_x64_linux_hotspot_21.0.13.1_2.tar.gz
ARG JRE_SHA256=18f44fab9065217f3ba61d0eef8a7b5f3c3713aa7293001b0d4ac10ede3850f0

# -----------------------------------------------------------------------------
# Stage 1: Builder (Wolfi OS + Eclipse Temurin 21 JRE + kc.sh build)
# -----------------------------------------------------------------------------
FROM ${WOLFI_BASE_IMAGE} AS builder

ARG KEYCLOAK_VERSION
ARG KEYCLOAK_SHA1
ARG JRE_URL
ARG JRE_SHA256

USER root

RUN apk add --no-cache bash ca-certificates curl

# Install & verify Eclipse Temurin 21 JRE
RUN mkdir -p /opt/java && \
    curl -fsSL "${JRE_URL}" -o /tmp/jre.tar.gz && \
    echo "${JRE_SHA256}  /tmp/jre.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/jre.tar.gz -C /opt/java --strip-components=1 && \
    rm -f /tmp/jre.tar.gz

# Install & verify official Keycloak distribution
RUN mkdir -p /opt/keycloak && \
    curl -fsSL "https://github.com/keycloak/keycloak/releases/download/${KEYCLOAK_VERSION}/keycloak-${KEYCLOAK_VERSION}.tar.gz" -o /tmp/keycloak.tar.gz && \
    if [ -n "${KEYCLOAK_SHA1}" ]; then \
      echo "${KEYCLOAK_SHA1}  /tmp/keycloak.tar.gz" | sha1sum -c - ; \
    fi && \
    tar -xzf /tmp/keycloak.tar.gz -C /opt/keycloak --strip-components=1 && \
    rm -f /tmp/keycloak.tar.gz

ENV JAVA_HOME=/opt/java \
    PATH="/opt/java/bin:/opt/keycloak/bin:${PATH}"

# Build-time Keycloak configuration (baked into Quarkus augmented artifacts)
ENV KC_DB=postgres \
    KC_HTTP_RELATIVE_PATH=/auth \
    KC_HEALTH_ENABLED=true \
    KC_METRICS_ENABLED=true \
    KC_CACHE=ispn \
    KC_CACHE_STACK=kubernetes \
    KC_FEATURES=opentelemetry-metrics,opentelemetry-logs \
    KC_TRACING_ENABLED=true \
    KC_TELEMETRY_METRICS_ENABLED=true \
    KC_TELEMETRY_LOGS_ENABLED=true

# Custom Keycloakify themes / providers
COPY providers/*.jar /opt/keycloak/providers/

RUN /opt/keycloak/bin/kc.sh build

# -----------------------------------------------------------------------------
# Stage 2: Minimal Hardened Wolfi Runtime
# -----------------------------------------------------------------------------
FROM ${WOLFI_BASE_IMAGE}

ARG KEYCLOAK_VERSION
ARG JRE_VERSION

LABEL org.opencontainers.image.title="Keycloak OCI (Wolfi OS + Eclipse Temurin 21)" \
      org.opencontainers.image.description="Hardened Wolfi OS Keycloak OCI 1.1 image with Eclipse Temurin 21, PostgreSQL, Health, Kubernetes Infinispan cache, and OpenTelemetry" \
      org.opencontainers.image.version="${KEYCLOAK_VERSION}" \
      org.opencontainers.image.source="https://github.com/taha2samy-3/keycloak-oci" \
      org.opencontainers.image.base.name="cgr.dev/chainguard/wolfi-base"

USER root

RUN apk add --no-cache bash ca-certificates tzdata zlib && \
    addgroup -g 1000 keycloak && \
    adduser -u 1000 -G keycloak -D -h /opt/keycloak -s /sbin/nologin keycloak

COPY --from=builder --chown=1000:1000 /opt/java /opt/java
COPY --from=builder --chown=1000:1000 /opt/keycloak /opt/keycloak

USER 1000:1000
WORKDIR /opt/keycloak

ENV JAVA_HOME=/opt/java \
    PATH="/opt/java/bin:/opt/keycloak/bin:${PATH}"

EXPOSE 8080 8443 9000

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start", "--optimized"]
