#!/usr/bin/env bash
set -euo pipefail

# build_macos.sh
# Automates verification, build, optional signing, DMG creation and notarization for macOS.
# Run on your Mac (zsh):
#   chmod +x scripts/build_macos.sh
#   ./scripts/build_macos.sh --skip-notarize

APP_NAME="bale_phone"
BUILD_DIR="build/macos/Build/Products/Release"
DMG_NAME="${APP_NAME}.dmg"

show_help() {
  cat <<EOF
Usage: $0 [--sign "IDENTITY"] [--notarize --apple-id EMAIL --team-id TEAMID --password KEYCHAIN_ITEM]
Options:
  --sign "IDENTITY"         Sign the .app with this codesign identity (Developer ID Application: ...)
  --notarize                 Submit the DMG for notarization (requires --apple-id, --team-id, --password)
  --apple-id EMAIL           Apple ID email for notarytool
  --team-id TEAMID           Apple Team ID for notarytool
  --password KEYCHAIN_ITEM   Keychain item reference (e.g. @keychain:AC_PASSWORD) for notarytool
  --skip-notarize            Create DMG but skip notarization
  -h, --help                 Show this help
EOF
}

# Parse args
SIGN_ID=""
NOTARIZE=false
APPLE_ID=""
TEAM_ID=""
PASSWORD=""
SKIP_NOTARIZE=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --sign)
      SIGN_ID="$2"; shift 2;;
    --notarize)
      NOTARIZE=true; shift;;
    --apple-id)
      APPLE_ID="$2"; shift 2;;
    --team-id)
      TEAM_ID="$2"; shift 2;;
    --password)
      PASSWORD="$2"; shift 2;;
    --skip-notarize)
      SKIP_NOTARIZE=true; shift;;
    -h|--help)
      show_help; exit 0;;
    *)
      echo "Unknown arg: $1"; show_help; exit 1;;
  esac
done

# 1) Verify tools
if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: flutter not found in PATH. Install Flutter and add it to your PATH: https://docs.flutter.dev/get-started/install"
  exit 2
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: xcodebuild not found. Install Xcode from the App Store."
  exit 2
fi

# Optional notary tools
if $NOTARIZE && ! command -v xcrun >/dev/null 2>&1; then
  echo "ERROR: xcrun not available for notarization."
  exit 2
fi

# 2) Enable macOS desktop (idempotent)
flutter config --enable-macos-desktop || true

# 3) Fetch packages
flutter pub get

# 4) Build release macOS app
echo "Building release macOS app..."
flutter build macos --release

APP_PATH="$BUILD_DIR/${APP_NAME}.app"
if [ ! -d "$APP_PATH" ]; then
  echo "ERROR: expected app not found at $APP_PATH"
  ls -l "$BUILD_DIR" || true
  exit 3
fi

echo "Built app: $APP_PATH"

# 5) Optional codesign
if [ -n "$SIGN_ID" ]; then
  echo "Signing app with identity: $SIGN_ID"
  # If you have entitlements, add: --entitlements path/to/entitlements.plist
  codesign --options runtime --timestamp --sign "$SIGN_ID" "$APP_PATH"
  echo "Signature info:"
  codesign -dv --verbose=4 "$APP_PATH" || true
fi

# 6) Create DMG
TMP_STAGING="/tmp/${APP_NAME}_staging"
rm -rf "$TMP_STAGING"
mkdir -p "$TMP_STAGING"
cp -R "$APP_PATH" "$TMP_STAGING/"

echo "Creating compressed DMG: $DMG_NAME"
hdiutil create -volname "$APP_NAME" -srcfolder "$TMP_STAGING" -ov -format UDZO "$DMG_NAME"
ls -lh "$DMG_NAME"

# 7) Notarize (optional)
if [ "$SKIP_NOTARIZE" = true ]; then
  echo "Skipping notarization as requested."
elif $NOTARIZE; then
  if [ -z "$APPLE_ID" ] || [ -z "$TEAM_ID" ] || [ -z "$PASSWORD" ]; then
    echo "ERROR: notarize requested but missing --apple-id, --team-id, or --password"
    exit 4
  fi
  echo "Submitting $DMG_NAME for notarization (this may take several minutes)..."
  xcrun notarytool submit "$DMG_NAME" --apple-id "$APPLE_ID" --team-id "$TEAM_ID" --password "$PASSWORD" --wait
  echo "Stapling notarization ticket to $DMG_NAME"
  xcrun stapler staple "$DMG_NAME"
  echo "Notarization done and stapled."
else
  echo "Notarization not requested. To notarize, re-run with --notarize and supply Apple credentials."
fi

echo "Done. Output DMG: $(pwd)/$DMG_NAME"
exit 0
