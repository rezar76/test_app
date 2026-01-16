#!/bin/bash
# xcrun_wrapper.sh - Wrapper that sanitizes environment before calling xcrun
# Place in project and point CC to this script

# Unset all non-macOS deployment targets
unset IPHONEOS_DEPLOYMENT_TARGET
unset TVOS_DEPLOYMENT_TARGET  
unset WATCHOS_DEPLOYMENT_TARGET
unset XROS_DEPLOYMENT_TARGET
unset DRIVERKIT_DEPLOYMENT_TARGET

# Keep only macOS target
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-10.15}"

# Call the real xcrun with all original arguments
exec /usr/bin/xcrun "$@"
