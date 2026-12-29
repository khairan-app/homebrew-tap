#!/usr/bin/env bash
# Moves Casks/khairan.rb to the latest published release of Khairan, and changes nothing when it
# is already there. The checksum comes from the release's SHA256SUMS, accepted only when it is
# signed by the release key (release-signers), then compared with the downloaded .dmg: whoever
# could change the release's files on GitHub still cannot change what this tap installs.
#
#   scripts/update-cask.sh        # needs curl and ssh-keygen; run by .github/workflows/update.yml
set -euo pipefail
cd "$(dirname "$0")/.."

REPO=khairan-app/khairan
CASK=Casks/khairan.rb

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | awk '{print $1}'; }

current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$CASK")
# The address of the latest release ends with its tag: no API, no rate limit.
latest=$(curl -fsSLI --retry 3 -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest")
latest=${latest##*/v}
[[ "$current" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "unreadable version in $CASK: $current"
[[ "$latest" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "unexpected latest release: $latest"
if [[ "$latest" == "$current" ]]; then
  echo "Already at $current."
  exit 0
fi
newest=$(printf '%s\n%s\n' "$current" "$latest" | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)
[[ "$newest" == "$latest" ]] || fail "the latest release ($latest) is older than the cask ($current)."

file="Khairan-$latest-macos-arm64.dmg"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for f in SHA256SUMS SHA256SUMS.sig "$file"; do
  curl -fsSL --retry 3 -o "$tmp/$f" "https://github.com/$REPO/releases/download/v$latest/$f" || fail "$f is missing from v$latest."
done
ssh-keygen -Y verify -f release-signers -I contact@khairan.app -n steno-release \
  -s "$tmp/SHA256SUMS.sig" < "$tmp/SHA256SUMS" >/dev/null || fail "SHA256SUMS of v$latest is not signed by the release key."
expected=$(awk -v f="$file" '$2 == f {print $1}' "$tmp/SHA256SUMS")
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || fail "$file is not listed once in the signed SHA256SUMS."
[[ "$(sha256 "$tmp/$file")" == "$expected" ]] || fail "$file does not match the signed SHA256SUMS."

sed -e "s/^  version \".*\"$/  version \"$latest\"/" -e "s/^  sha256 \".*\"$/  sha256 \"$expected\"/" "$CASK" > "$tmp/cask.rb"
if ! grep -qx "  version \"$latest\"" "$tmp/cask.rb" || ! grep -qx "  sha256 \"$expected\"" "$tmp/cask.rb"; then
  fail "$CASK did not take the new version."
fi
cat "$tmp/cask.rb" > "$CASK"
echo "Khairan $current -> $latest"
