#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test "$(uname -s)" = Darwin || { echo "This packaging step requires macOS and Xcode." >&2; exit 1; }
test -f extension/manifest.json
name='Game Claim'
bundle="${BUNDLE_ID:-io.github.pogopocoyo.gameclaim}"
work="$(mktemp -d "${TMPDIR:-/tmp}/fgc-ios.XXXXXX")"
trap 'rm -rf "$work"' EXIT
tool='safari-web-extension-packager'
if ! xcrun --find "$tool" >/dev/null 2>&1; then tool='safari-web-extension-converter'; fi
xcrun "$tool" "$PWD/extension" --project-location "$work/project" --app-name "$name" \
  --bundle-identifier "$bundle" --swift --ios-only --copy-resources --no-open --no-prompt
project="$(find "$work/project" -type d -name '*.xcodeproj' -print -quit)"
test -n "$project"
scheme="$(xcodebuild -list -json -project "$project" | python3 -c '
import json, sys
name = sys.argv[1]
schemes = json.load(sys.stdin)["project"]["schemes"]
matches = [s for s in schemes if s in (name, name + " (iOS)")]
if len(matches) != 1:
    sys.exit("Could not identify app scheme: " + repr(schemes))
print(matches[0])
' "$name")"
xcodebuild -project "$project" -scheme "$scheme" -configuration Release \
  -destination 'generic/platform=iOS' -sdk iphoneos -derivedDataPath "$work/derived" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO IPHONEOS_DEPLOYMENT_TARGET=17.0 build
app="$(find "$work/derived/Build/Products/Release-iphoneos" -maxdepth 1 -name '*.app' -type d -print -quit)"
test -n "$app"
test -n "$(find "$app/PlugIns" -name '*.appex' -type d -print -quit)"
mkdir "$work/Payload"
ditto "$app" "$work/Payload/$(basename "$app")"
result="$PWD/GameClaim-unsigned.ipa"
if [[ -e "$result" ]]; then
  echo "Move the existing $result before rebuilding." >&2
  exit 1
fi
(cd "$work" && /usr/bin/ditto -c -k --keepParent Payload "$result")
printf 'Unsigned IPA: %s\n' "$result"
