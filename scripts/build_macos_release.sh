#!/bin/bash
# build_macos_release.sh — Build Flutter macOS release with sanitized environment
# Unsets conflicting deployment target variables that cause build failures

set -e

cd "$(dirname "$0")/.."

echo "==> Sanitizing environment..."
# Unset all non-macOS deployment targets (these cause 'conflicting deployment targets' errors)
unset IPHONEOS_DEPLOYMENT_TARGET
unset TVOS_DEPLOYMENT_TARGET
unset WATCHOS_DEPLOYMENT_TARGET
unset XROS_DEPLOYMENT_TARGET
unset DRIVERKIT_DEPLOYMENT_TARGET

# Set macOS deployment target
export MACOSX_DEPLOYMENT_TARGET=10.15

echo "==> Building macOS release..."
flutter build macos --release

echo ""
echo "==> Build complete!"
echo "App bundle: build/macos/Build/Products/Release/bale_phone.app"
echo ""
echo "To run the app:"
echo "  open build/macos/Build/Products/Release/bale_phone.app"
