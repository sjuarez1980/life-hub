# The Life Hub backend: PocketBase with our migrations and hooks.
# Build from backend/docker with `docker compose build` (context: backend/).
#
# Keep PB_VERSION in step with $Version in backend/scripts/get-pocketbase.ps1
# (backend/tests/test/pinned_version_test.dart checks this).

FROM alpine:3.25

ARG PB_VERSION=0.40.6
# Set automatically by `docker buildx` / compose (amd64 or arm64).
ARG TARGETARCH=amd64

RUN apk add --no-cache ca-certificates unzip wget \
 && addgroup -S pocketbase && adduser -S -G pocketbase pocketbase

WORKDIR /pb

# Download, verify against the release checksums, unpack.
RUN set -eux; \
    zip="pocketbase_${PB_VERSION}_linux_${TARGETARCH}.zip"; \
    base="https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}"; \
    wget -q "${base}/${zip}" "${base}/checksums.txt"; \
    grep " ${zip}\$" checksums.txt | sha256sum -c -; \
    unzip -q "${zip}" pocketbase -d /pb; \
    rm "${zip}" checksums.txt; \
    /pb/pocketbase --version

COPY pb_migrations /pb/pb_migrations
COPY pb_hooks /pb/pb_hooks

# pb_data (database and uploads) and pb_public (the Flutter web build) are
# mounted at run time; see compose.yaml.
RUN mkdir -p /pb/pb_data /pb/pb_public && chown -R pocketbase:pocketbase /pb/pb_data
USER pocketbase

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/api/health || exit 1

# --indexFallback (on by default) serves index.html for unknown paths, so
# typed web-app URLs like /weekly work. Auto-migrations are off: the schema
# comes only from pb_migrations.
ENTRYPOINT ["/pb/pocketbase", "serve", \
  "--http=0.0.0.0:8080", \
  "--dir=/pb/pb_data", \
  "--migrationsDir=/pb/pb_migrations", \
  "--hooksDir=/pb/pb_hooks", \
  "--publicDir=/pb/pb_public", \
  "--automigrate=false", \
  "--encryptionEnv=PB_ENCRYPTION_KEY"]
