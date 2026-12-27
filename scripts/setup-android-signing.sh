#!/usr/bin/env bash
# One-time: create the release keystore, store it in GitHub Actions secrets, and keep a backup on this computer.
# Needs: keytool (JDK), openssl and `gh` logged in with access to the repo. Nothing is written to the repo, no secret is printed.
# Safe to run again: an existing backup is reused, so the key (and the fingerprint the server knows) stays the same.
set -euo pipefail
REPO="${1:-roee1454/inkmind-companion}"
DIR="${ANDROID_SIGNING_DIR:-$HOME/.config/inkmind/android-signing}"
JKS="$DIR/release.jks"
PASS_FILE="$DIR/password"
ALIAS=inkmind

for tool in keytool openssl gh; do
  command -v "$tool" >/dev/null || { echo "Missing: $tool" >&2; exit 1; }
done
SECRETS="$(gh secret list --repo "$REPO")" || { echo "gh cannot read the secrets of $REPO" >&2; exit 1; }

umask 077
if [ -f "$JKS" ] && [ -f "$PASS_FILE" ]; then
  echo "Using the keystore already in $DIR"
elif [ -e "$JKS" ] || [ -e "$PASS_FILE" ]; then
  echo "$DIR holds only half of a backup. Look at it before running this again." >&2; exit 1
elif grep -q '^ANDROID_KEYSTORE_BASE64' <<<"$SECRETS"; then
  echo "$REPO already has a keystore, and there is no backup of it here. A new one would force everyone to reinstall." >&2; exit 1
else
  mkdir -p "$DIR"
  openssl rand -hex 24 | tr -d '\n' > "$PASS_FILE"
  keytool -genkeypair -keystore "$JKS" -storetype PKCS12 -alias "$ALIAS" \
    -keyalg RSA -keysize 2048 -validity 10000 -storepass:file "$PASS_FILE" \
    -dname "CN=Inkmind Companion, O=Inkmind" >/dev/null 2>&1 || { rm -f "$JKS" "$PASS_FILE"; echo "keytool failed" >&2; exit 1; }
  echo "Created a keystore in $DIR"
fi

openssl base64 -A -in "$JKS" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$REPO"
gh secret set ANDROID_KEYSTORE_PASSWORD --repo "$REPO" < "$PASS_FILE"
gh secret set ANDROID_KEY_PASSWORD --repo "$REPO" < "$PASS_FILE"
printf %s "$ALIAS" | gh secret set ANDROID_KEY_ALIAS --repo "$REPO"

# Public values: the server needs them to accept links and passkeys from this app.
digest() { keytool -exportcert -keystore "$JKS" -alias "$ALIAS" -storepass:file "$PASS_FILE" 2>/dev/null | openssl dgst -sha256 "$@"; }
echo
echo "Add to the server's env (comma-separated, next to what is already there):"
echo "ANDROID_CERT_SHA256: $(digest -c -r | cut -d' ' -f1 | tr a-f A-F | sed 's/../&:/g;s/:$//')"
echo "WEBAUTHN_ORIGINS:    android:apk-key-hash:$(digest -binary | openssl base64 -A | tr '+/' '-_' | tr -d '=')"
echo
echo "Keep a copy of $DIR somewhere safe: losing it means everyone must reinstall the app."
