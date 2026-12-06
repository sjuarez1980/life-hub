# The Life Hub server: the pinned PocketBase with our migrations, hooks and
# the Flutter web app baked in.
#
# The build context is the stack folder that scripts/build-release.ps1
# assembles (build/stack/lifehub), which holds this file, compose.yaml,
# pb_migrations/, pb_hooks/ and pb_public/ (the web build). On the server
# that folder is the Dockge stack /mnt/olympus/stacks/lifehub.
#
# Keep PB_VERSION in step with $Version in backend/scripts/get-pocketbase.ps1
# (backend/tests/test/pinned_version_test.dart checks this).

FROM alpine:3.25

ARG PB_VERSION=0.40.6
# Set automatically by `docker buildx` / compose (amd64 or arm64).
ARG TARGETARCH=amd64
# The user the server runs as. 568 is TrueNAS's "apps" user, so the
# pb_data dataset can be owned by apps:apps.
ARG PUID=568
ARG PGID=568

RUN apk add --no-cache ca-certificates tzdata unzip wget \
 && addgroup -S -g "${PGID}" lifehub \
 && adduser -S -D -H -u "${PUID}" -G lifehub lifehub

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
COPY pb_public /pb/pb_public

# pb_data (database, uploads, backups) is a bind mount; see compose.yaml.
RUN mkdir -p /pb/pb_data && chown -R "${PUID}:${PGID}" /pb/pb_data
USER ${PUID}:${PGID}

EXPOSE 8080

# --indexFallback (on by default) serves index.html for unknown paths, so
# typed web-app addresses like /weekly work. Auto-migrations are off: the
# schema comes only from pb_migrations. App settings (mail password and so
# on) are encrypted with PB_ENCRYPTION_KEY.
ENTRYPOINT ["/pb/pocketbase", "serve", \
  "--http=0.0.0.0:8080", \
  "--dir=/pb/pb_data", \
  "--migrationsDir=/pb/pb_migrations", \
  "--hooksDir=/pb/pb_hooks", \
  "--publicDir=/pb/pb_public", \
  "--automigrate=false", \
  "--encryptionEnv=PB_ENCRYPTION_KEY"]
