#!/usr/bin/env bash
#
# prep-signing-bundle.sh
#
# Reads your Apple Distribution .p12 and App Store provisioning profile,
# base64-encodes them, and prints them to stdout so you can copy-paste
# into GitHub → Settings → Secrets and variables → Actions.
#
# Usage:
#   ./scripts/prep-signing-bundle.sh path/to/AppleDist.p12 path/to/App_Store.mobileprovision
#
# This script does NOT upload anything. It just prints the base64 text.
# ----------------------------------------------------------------------

set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <AppleDistribution.p12> <App_Store.mobileprovision>" >&2
  exit 1
fi

P12="$1"
PROFILE="$2"

[[ -f "$P12"     ]] || { echo ".p12 not found: $P12"     >&2; exit 1; }
[[ -f "$PROFILE" ]] || { echo ".mobileprovision not found: $PROFILE" >&2; exit 1; }

hr() { printf '%s\n' "------------------------------------------------------------"; }

hr
echo "IOS_DIST_CERT_P12_BASE64  (paste into GitHub secret of same name):"
hr
base64 -i "$P12" | tr -d '\n'
echo

hr
echo "IOS_PROVISIONING_PROFILE_BASE64  (paste into GitHub secret):"
hr
base64 -i "$PROFILE" | tr -d '\n'
echo

hr
echo "Also set these GitHub secrets:"
echo "  IOS_DIST_CERT_PASSWORD        — the password you set when exporting the .p12"
echo "  KEYCHAIN_PASSWORD             — any random string, e.g. \$(openssl rand -hex 16)"
echo "  DEVELOPMENT_TEAM              — your 10-char Apple Team ID"
echo "  APP_STORE_CONNECT_KEY_ID      — 10-char key ID from App Store Connect API"
echo "  APP_STORE_CONNECT_ISSUER_ID   — UUID issuer ID"
echo "  APP_STORE_CONNECT_KEY_P8      — full contents of your AuthKey_*.p8 file"
hr
