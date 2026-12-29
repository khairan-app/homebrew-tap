#!/usr/bin/env bash
# Installs the cask of this checkout with Homebrew, checks it, then removes it. It replaces and
# removes /Applications/Khairan.app: it only runs on a machine made for that (GitHub Actions).
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "${GITHUB_ACTIONS:-}" == true ]] || { echo "This would remove your own Khairan: run it in GitHub Actions."; exit 1; }

export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1
TAP=khairan-app/tap
APP=/Applications/Khairan.app
DATA="$HOME/Library/Application Support/Khairan"
version=$(sed -n 's/^  version "\(.*\)"$/\1/p' Casks/khairan.rb)

echo "::group::Tap"
brew tap "$TAP" "$PWD"
# The tap is a clone of the last commit: give it the cask as it is here.
cp Casks/khairan.rb "$(brew --repository "$TAP")/Casks/khairan.rb"
brew trust --cask "$TAP/khairan"
echo "::endgroup::"

echo "::group::Style and audit"
brew style Casks/khairan.rb
brew audit --cask --online "$TAP/khairan"
echo "::endgroup::"

echo "::group::Install"
brew install --cask "$TAP/khairan"
[[ "$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")" == "$version" ]]
codesign --verify --deep --strict "$APP"
spctl --assess --verbose=2 "$APP"
[[ "$(readlink "$(brew --prefix)/bin/khairan")" == "$APP/Contents/MacOS/khairan" ]]
khairan --version | grep -F "$version"
"$APP/Contents/MacOS/khairan-audio" --version
echo "::endgroup::"

echo "::group::Uninstall, and the notes stay"
mkdir -p "$DATA" && echo kept > "$DATA/a-note"
brew uninstall --cask --zap "$TAP/khairan"
[[ ! -e "$APP" && ! -e "$(brew --prefix)/bin/khairan" ]]
[[ "$(cat "$DATA/a-note")" == kept ]]
echo "::endgroup::"

echo "::group::Adopt the app that install.sh put there"
curl -fsSL --retry 3 "https://github.com/khairan-app/khairan/releases/download/v$version/Khairan-$version-macos-arm64.tar.gz" |
  tar -xzf - -C /Applications Khairan.app
before=$(stat -f %i "$APP")
if brew install --cask "$TAP/khairan"; then echo "Homebrew replaced an app it had not installed."; exit 1; fi
brew install --cask --adopt "$TAP/khairan"
[[ "$(stat -f %i "$APP")" == "$before" ]]
brew list --cask khairan >/dev/null
khairan --version | grep -F "$version"
brew uninstall --cask "$TAP/khairan"
echo "::endgroup::"
echo "Khairan $version installs, is adopted and uninstalls with Homebrew."
