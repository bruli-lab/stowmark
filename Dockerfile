# syntax=docker/dockerfile:1.29

FROM --platform=$BUILDPLATFORM golang:1.27.5 AS builder
WORKDIR /src

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod go mod download

COPY . .

ARG TARGETOS
ARG TARGETARCH
ARG VERSION=dev

RUN --mount=type=cache,target=/root/.cache/go-build \
    --mount=type=cache,target=/go/pkg/mod \
    CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build -trimpath \
      -ldflags="-s -w -X github.com/bruli-lab/stowmark/internal/infra/cli.version=${VERSION}" \
      -o /out/stowmark ./cmd/cli

FROM gcr.io/distroless/static-debian13:nonroot

COPY --from=builder --chmod=0555 /out/stowmark /usr/local/bin/stowmark

USER 65532:65532

ENTRYPOINT ["/usr/local/bin/stowmark"]
