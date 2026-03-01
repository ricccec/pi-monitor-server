#!/usr/bin/env bash
set -euo pipefail

# Purpose: create a release tarball under $PACKAGE_DIR/output
#
# This script collects the runtime/build artifacts and packages them into
# a compressed tarball plus a SHA256 checksum. Files/folders used to build
# the tarball (copied into "$PACKAGE_DIR/content") are:
# - "$BUILD_DIR" (dist): compiled JavaScript output produced by the build
# - config: runtime configuration files used by the server
# - scripts: helper/operational scripts included with the release
# - systemd: optional systemd unit files (copied if present)
# - nginx: optional nginx configuration (copied if present)
#
# The script also writes a small METADATA file (version and builtAt) and
# places the resulting tarball and its .sha256 file in "$PACKAGE_DIR/output".
# Run via `npm run package` in CI to produce artifacts for upload.

ROOT_DIR=$(dirname "$0")/..
cd "$ROOT_DIR"

BUILD_DIR=dist
PACKAGE_DIR=build/package
VERSION=$(node -p "require('./package.json').version")
TARBALL_NAME=pi-monitor-server-$VERSION.tar.gz
rm -rf "$PACKAGE_DIR"
mkdir -p "$PACKAGE_DIR/content"

# Copy artifacts
cp -R "$BUILD_DIR" "$PACKAGE_DIR/content/dist"
cp -R config "$PACKAGE_DIR/content/config" 2>/dev/null || true
cp -R scripts "$PACKAGE_DIR/content/scripts" 2>/dev/null || true
cp -R systemd "$PACKAGE_DIR/content/systemd" 2>/dev/null || true
cp -R nginx "$PACKAGE_DIR/content/nginx" 2>/dev/null || true

# Include metadata
cat <<EOF > "$PACKAGE_DIR/content/METADATA"
version=$VERSION
builtAt=$(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF

# Create tarball and checksum file in $PACKAGE_DIR/output
mkdir -p "$PACKAGE_DIR/output"
TARBALL_PATH="$PACKAGE_DIR/output/$TARBALL_NAME"
tar -czf "$TARBALL_PATH" -C "$PACKAGE_DIR/content" .
sha256sum "$TARBALL_PATH" > "$PACKAGE_DIR/output/$TARBALL_NAME.sha256"

# Print summary for CI
ls -lh "$PACKAGE_DIR/output"
ls "$PACKAGE_DIR/output"
