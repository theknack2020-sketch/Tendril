#!/bin/bash
# Tendril — Automated App Store Screenshots
# Generates screenshots for all 5 locales on iPhone 16 Pro (6.7")
set -e

PROJECT_DIR="/Users/ufuk/IOS/Tendril"
SCREENSHOTS_DIR="$PROJECT_DIR/fastlane/screenshots"
SCHEME="Tendril"
SIMULATOR="iPhone 16 Pro"

# Locale mapping: xcstrings locale → App Store Connect locale → launch args
declare -A LOCALES
LOCALES=(
  ["en-US"]="en"
  ["ja"]="ja"
  ["ko"]="ko"
  ["de-DE"]="de"
  ["pt-BR"]="pt-BR"
)

echo "=== Tendril Screenshot Automation ==="
echo ""

# 1. Build
echo "→ Building..."
cd "$PROJECT_DIR"
xcodegen generate 2>&1 | tail -1
xcodebuild -scheme "$SCHEME" -destination "platform=iOS Simulator,name=$SIMULATOR" clean build 2>&1 | tail -1

APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData/Tendril-*/Build/Products/Debug-iphonesimulator -name "Tendril.app" -type d 2>/dev/null | head -1)

if [ -z "$APP_PATH" ]; then
  echo "ERROR: Could not find built app"
  exit 1
fi

echo "→ App: $APP_PATH"

# 2. Boot simulator
echo "→ Booting $SIMULATOR..."
xcrun simctl boot "$SIMULATOR" 2>/dev/null || true
sleep 2

for ASC_LOCALE in "${!LOCALES[@]}"; do
  LANG="${LOCALES[$ASC_LOCALE]}"
  OUT_DIR="$SCREENSHOTS_DIR/$ASC_LOCALE"
  mkdir -p "$OUT_DIR"

  echo ""
  echo "=== $ASC_LOCALE ($LANG) ==="

  # Fresh install with demo data
  xcrun simctl terminate booted com.ufuk.tendril 2>/dev/null || true
  xcrun simctl uninstall booted com.ufuk.tendril 2>/dev/null || true
  xcrun simctl install booted "$APP_PATH"

  # Launch with demo mode + locale
  xcrun simctl launch booted com.ufuk.tendril -DEMO_MODE -AppleLanguages "($LANG)" -AppleLocale "${LANG}_${LANG^^}" 2>/dev/null
  sleep 4

  # Screenshot 1: Today view with habits
  echo "  📸 Today view"
  xcrun simctl io booted screenshot "$OUT_DIR/01_today.png"
  sleep 1

  echo "  ✅ $ASC_LOCALE done (1 screenshot per locale — extend for more)"
done

echo ""
echo "=== Screenshots complete ==="
echo "Output: $SCREENSHOTS_DIR"
find "$SCREENSHOTS_DIR" -name "*.png" | wc -l | xargs -I{} echo "Total: {} screenshots"
