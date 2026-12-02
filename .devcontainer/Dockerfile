# syntax=docker/dockerfile:1
#
# Immutable build environment for LineageOS / OnePlus 9R (lemonades).
# Package list mirrors https://wiki.lineageos.org/devices/lemonades/build/
#
# Immutability contract:
#   - everything the build needs is baked in here;
#   - the source tree and ccache live OUTSIDE, in the mounts declared in
#     devcontainer.json, so rebuilding this image never touches your tree.
#
# For reproducible builds, pin the base image to a digest:
#   podman pull docker.io/library/ubuntu:24.04
#   podman image inspect --format '{{.Digest}}' docker.io/library/ubuntu:24.04
# then use  FROM docker.io/library/ubuntu:24.04@sha256:<digest>

FROM docker.io/library/ubuntu:24.04

ENV LANG=C.UTF-8 \
    USE_CCACHE=1 \
    CCACHE_EXEC=/usr/bin/ccache \
    CCACHE_DIR=/home/builder/.ccache \
    CCACHE_COMPRESS=true

ENV HTTPS_PROXY= \
    HTTP_PROXY= \
    https_proxy= \
    http_proxy=

# Toolchain. `xxd` is a standalone package on 24.04; on 26.04+ swap
# libxml2 -> libxml2-16 as the wiki instructs.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bc bison build-essential ca-certificates ccache curl e2fsprogs erofs-utils file flex \
        g++-multilib gcc-multilib git git-lfs gnupg gperf imagemagick kmod \
        lib32readline-dev lib32z1-dev libdw-dev libelf-dev libgnutls28-dev \
        libsdl1.2-dev libssl-dev libxml2 libxml2-utils lzop pngcrush \
        protobuf-compiler python3 python3-protobuf python-is-python3 \
        rsync schedtool squashfs-tools sudo unzip wget xsltproc xxd zip \
        zlib1g-dev \
        nano \
    && rm -rf /var/lib/apt/lists/*

COPY fetch_artifact.sh /tmp/fetch_artifact.sh
RUN chmod +x /tmp/fetch_artifact.sh

# repo launcher (https://storage.googleapis.com/git-repo-downloads/repo).
# Pinning this by checksum is what makes the image truly repeatable.
RUN --mount=type=cache,target=/tmp/artifact-cache,sharing=locked \
    /tmp/fetch_artifact.sh \
    https://storage.googleapis.com/git-repo-downloads/repo \
    /usr/local/bin/repo \
    && chmod 0755 /usr/local/bin/repo

# adb / fastboot, for extracting proprietary blobs.
RUN --mount=type=cache,target=/tmp/artifact-cache,sharing=locked \
    /tmp/fetch_artifact.sh \
    https://dl.google.com/android/repository/platform-tools-latest-linux.zip \
    /tmp/platform-tools.zip \
    && unzip -q /tmp/platform-tools.zip -d /opt \
    && rm -f /tmp/platform-tools.zip \
    && ln -sf /opt/platform-tools/adb /usr/local/bin/adb \
    && ln -sf /opt/platform-tools/fastboot /usr/local/bin/fastboot

# Non-root build user. The name here must match "remoteUser" in
# devcontainer.json. The numeric UID is irrelevant: the extension rebuilds this
# image with an extra stage that renumbers this user to your host UID/GID. 2000
# rather than 1000 so it cannot collide with the uid-1000 user that many base
# images ship (`vscode`, `ubuntu`, ...), which makes useradd fail outright.
RUN useradd --create-home --uid 2000 --shell /bin/bash builder \
    # && echo 'builder ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/builder \
    # && chmod 0440 /etc/sudoers.d/builder \
    && git lfs install --system \
    && mkdir -p /home/builder/.ccache /home/builder/android \
    && chown -R builder:builder /home/builder

USER builder
WORKDIR /home/builder

# No ENTRYPOINT/CMD: the extension forces `bash -c '<keepalive loop>'`.
