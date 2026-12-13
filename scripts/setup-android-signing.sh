#!/usr/bin/env bash
# One-time: create the release keystore and store it ONLY in GitHub Actions secrets.
# Needs: keytool (JDK) and `gh` logged in with access to the repo. Nothing is written to the repo.
set -euo pipefail
REPO="${1:-roee1454/inkmind-companion}"
DIR="$(mktemp -d)"; trap 'rm -rf "$DIR"' EXIT
PASS="$(openssl rand -base64 24 | tr -d '/+=')"
keytool -genkeypair -v -keystore "$DIR/release.jks" -storetype JKS -alias inkmind \
  -keyalg RSA -keysize 2048 -validity 10000 -storepass "$PASS" -keypass "$PASS" \
  -dname "CN=Inkmind Companion, O=Inkmind" >/dev/null
base64 -w0 "$DIR/release.jks" 2>/dev/null | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$REPO" \
  || base64 -i "$DIR/release.jks" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$REPO"
printf %s "$PASS" | gh secret set ANDROID_KEYSTORE_PASSWORD --repo "$REPO"
printf %s "$PASS" | gh secret set ANDROID_KEY_PASSWORD --repo "$REPO"
printf %s inkmind | gh secret set ANDROID_KEY_ALIAS --repo "$REPO"
echo "Done. Back up the keystore if you want a copy: it exists only in GitHub secrets now."
echo "Tip: to keep a backup, re-run keytool yourself before this; losing it means users must reinstall."
