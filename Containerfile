# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build-ctx /

# Using own mirror of fedora-bootc from https://github.com/TypicalAM/fedora-bootc to allow for better package caching
FROM docker.io/typicalam/fedora-bootc:44@sha256:7f79d6f122cf342dcb5891ed6c670f036c993ea6dc2733a5b5e5b79bc428dc8a AS base

LABEL org.opencontainers.image.title="Custom fedora bootc"
LABEL org.opencontainers.image.description="Customized image of Fedora Bootc"
LABEL org.opencontainers.image.source="https://github.com/TypicalAM/nuclear"
LABEL org.opencontainers.image.licenses="MIT"
LABEL ostree.bootable=1
LABEL containers.bootc=1

COPY system /

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=cache,dst=/var/lib/systemd \
    --mount=type=tmpfs,dst=/tmp \
    rm -rf /opt && \
    ln -s -T /var/opt /opt && \
    mkdir -p /var/nix && \
    mkdir -p /nix && \
    mkdir /var/roothome && \
    /ctx/install-rpm-packages && \
    /ctx/install-extra-packages && \
    /ctx/install-sunshine && \
    /ctx/config-yubikey && \
    /ctx/config-systemd && \
    /ctx/config-themes && \
    /ctx/config-release-info && \
    /ctx/build-initramfs && \
    rm -rf /var/run /var/lib/dnf /var/roothome/.cache

RUN bootc container lint

FROM base AS nvidia

COPY nvidia /

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=cache,dst=/var/lib/systemd \
    --mount=type=tmpfs,dst=/tmp \
    --mount=type=secret,id=sb-key,target=/run/secrets/nuclear.key \
    /ctx/install-rpm-packages-nvidia && \
    /ctx/install-guesthouse && \
    /ctx/build-kmod && \
    /ctx/build-gpu-unlock && \
    /ctx/build-initramfs && \
    rm -rf /var/run /var/lib/dnf && \
    systemctl enable supergfxd.service

RUN bootc container lint
