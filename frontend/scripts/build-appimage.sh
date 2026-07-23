#!/usr/bin/env bash
# Builds a portable Linux AppImage for the Voice Work Log desktop widget.
#
# Why Docker: this repo is developed on Arch, whose glibc/GTK are newer than
# what's on a typical Ubuntu box. A binary built on Arch links against symbol
# versions an older/different distro doesn't have (glibc is forward-compatible
# only — old binaries run on new systems, never the reverse), which is why
# earlier AppImage attempts didn't run elsewhere. Building inside an Ubuntu
# 22.04 container (see docker/Dockerfile) pins the build to a widely-compatible
# baseline, so the result runs on Ubuntu 22.04+ and most current distros.
#
# Usage: frontend/scripts/build-appimage.sh
# Output: frontend/dist/*.AppImage
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."  # -> frontend/

IMAGE_TAG="voice-work-log-linux-builder"
REPO_ROOT="$(cd .. && pwd)"

echo "==> building the Ubuntu-based build image (cached after first run)"
docker build -t "$IMAGE_TAG" -f docker/Dockerfile .

echo "==> running the build in a container"
# Mount the whole repo, not just frontend/: pubspec.yaml depends on the
# sibling ../packages/shared_api_client via a relative path, so the container
# needs the same repo layout, not just this directory.
docker run --rm \
  -e HOST_UID="$(id -u)" \
  -e HOST_GID="$(id -g)" \
  -v "$REPO_ROOT":/repo \
  -w /repo/frontend \
  "$IMAGE_TAG"

echo
echo "Built: $(ls dist/*.AppImage 2>/dev/null)"
echo "Copy that file to the target machine, chmod +x it, and run it directly — no install step needed."
