# Builds the Linux desktop app against an old-enough glibc/GTK ABI that the
# resulting AppImage runs on any current Ubuntu (or other mainstream distro) —
# glibc is forward-compatible (old binaries run on newer systems, not the
# reverse), so we deliberately build on Ubuntu 22.04 rather than the host's
# Arch, whose bleeding-edge glibc/GTK an older/different system won't have.
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl git unzip xz-utils zip ca-certificates file \
    clang cmake ninja-build pkg-config \
    libgtk-3-dev liblzma-dev libsecret-1-dev libasound2-dev libjsoncpp-dev \
    python3 python3-pip python3-setuptools \
    patchelf desktop-file-utils fakeroot squashfs-tools zsync appstream \
    libgdk-pixbuf2.0-dev \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir appimage-builder

# Flutter SDK (stable channel), pinned via FLUTTER_VERSION so builds are
# reproducible instead of silently drifting to whatever "stable" means today.
ARG FLUTTER_VERSION=3.35.5
RUN git clone --branch ${FLUTTER_VERSION} --depth 1 \
    https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"

RUN git config --global --add safe.directory /opt/flutter \
    && flutter config --enable-linux-desktop --no-analytics \
    && flutter precache --linux \
    && flutter doctor -v

# The actual working directory is set at `docker run` time via `-w
# /repo/frontend` (see scripts/build-appimage.sh), since the repo — not just
# frontend/ — is what gets bind-mounted.
ENTRYPOINT ["scripts/docker-entrypoint.sh"]
