# syntax=docker/dockerfile:1
#
# Multi stage build of add-on container, see DEV.md for how to build it
#

# The version of go-daemon to build. Override this stage with
# "--build-context source=/path/to/go-daemon" to build a local copy.
FROM scratch AS source
ARG GO_DAEMON_VERSION=v1.2.1
ADD https://github.com/helto4real/go-daemon.git#${GO_DAEMON_VERSION} /

# STAGE 1: Build the binary. Go cross compiles, so this always runs natively.
FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS build

ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

# Go needs git for a module version that its proxy does not have yet, which is the
# case just after a release
RUN apk add --no-cache git

WORKDIR /src
COPY --from=source / .

# timetzdata embeds the time zones, so the log has local time
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} GOARM=${TARGETVARIANT#v} \
    go build -trimpath -buildvcs=false -tags timetzdata -ldflags="-s -w" -o /out/hassio ./hassio

# STAGE 2: Include binary in target add-on container
FROM alpine:3.24 AS runtime

COPY --from=build /out/hassio /hassio/hassio
COPY --from=build /src/hassio/config/go-daemon.yaml /hassio/config/go-daemon.yaml

WORKDIR /hassio
CMD ["/hassio/hassio"]

#
# LABEL target docker image
#

# Build arguments
ARG BUILD_ARCH
ARG BUILD_DATE
ARG BUILD_REF
ARG BUILD_VERSION

# Labels
LABEL \
    io.hass.name="Better presence" \
    io.hass.description="A smarter presence add-on written in golang" \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="addon" \
    io.hass.version="${BUILD_VERSION}" \
    org.opencontainers.image.title="Better presence" \
    org.opencontainers.image.description="A better presence, a community add-on written in golang" \
    org.opencontainers.image.created="${BUILD_DATE}" \
    org.opencontainers.image.revision="${BUILD_REF}" \
    org.opencontainers.image.source="https://github.com/helto4real/hassio-add-ons" \
    org.opencontainers.image.version="${BUILD_VERSION}"
