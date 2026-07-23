#!/usr/bin/env bash
# Runs inside the docker/Dockerfile builder image, cwd already set to
# /repo/frontend by `docker run -w` (see scripts/build-appimage.sh). The whole
# repo is mounted, not just frontend/, because pubspec.yaml depends on the
# sibling ../packages/shared_api_client via a relative path.
# Produces a release Linux bundle and packages it as an AppImage in dist/.
set -euo pipefail

# Every step below (pub get, build_runner, cmake, appimage-builder) runs as
# root and writes into the bind-mounted repo (.dart_tool/, linux/flutter/,
# build/, appimage-build/, dist/, *.g.dart, ...) — hand it all back to the
# host user on exit, success or failure, so a crash mid-build doesn't leave
# root-owned files the host user can't touch without sudo.
if [[ -n "${HOST_UID:-}" && -n "${HOST_GID:-}" ]]; then
  trap 'chown -R "${HOST_UID}:${HOST_GID}" /repo 2>/dev/null || true' EXIT
fi

echo "==> flutter pub get"
flutter pub get

echo "==> build_runner (freezed/riverpod/json codegen)"
dart run build_runner build --delete-conflicting-outputs

echo "==> flutter build linux --release"
# build/linux's CMakeCache bakes in an absolute source path; if a prior host
# (non-Docker) build left one there, it points at the host's path rather than
# this container's /repo/frontend mount and CMake refuses to proceed. Always
# start clean rather than trying to detect/reuse a possibly-stale cache.
rm -rf build/linux
flutter build linux --release

echo "==> assembling AppDir"
rm -rf AppDir
mkdir -p AppDir/usr/bin AppDir/usr/share/applications AppDir/usr/share/icons/hicolor/256x256/apps
# The Flutter bundle (binary + data/ + lib/) is self-contained and expects
# data/lib as siblings of the executable, so it all goes under usr/bin/ as one
# unit rather than split across the usual FHS bin/lib directories.
cp -r build/linux/x64/release/bundle/. AppDir/usr/bin/
cp linux-config/voice_work_log.desktop AppDir/usr/share/applications/
cp linux-config/voice_work_log.png AppDir/usr/share/icons/hicolor/256x256/apps/voice_work_log.png

echo "==> packaging AppImage (appimage-builder resolves & bundles system libs)"
appimage-builder --recipe AppImageBuilder.yml --skip-test

mkdir -p dist
mv -f ./*.AppImage dist/ 2>/dev/null || true

echo "==> done: $(ls dist/*.AppImage)"
