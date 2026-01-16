#!/bin/bash
# cc_wrapper.sh — Wrapper around xcrun cc that strips conflicting
# deployment-target environment variables before invoking the real compiler.
# This fixes the "conflicting deployment targets" error during Flutter macOS
# AOT snapshot assembly when Xcode exports IPHONEOS_*, TVOS_*, etc. alongside
# MACOSX_DEPLOYMENT_TARGET.

# Unset all non-macOS deployment target variables
unset IPHONEOS_DEPLOYMENT_TARGET
unset TVOS_DEPLOYMENT_TARGET
unset WATCHOS_DEPLOYMENT_TARGET
unset XROS_DEPLOYMENT_TARGET
unset DRIVERKIT_DEPLOYMENT_TARGET

# Ensure macOS target is sane (keep existing value or default to 10.15)
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-10.15}"

# Invoke the real cc via xcrun
exec /usr/bin/xcrun cc "$@"
