# Khairan with Homebrew

*English · [Français](README.fr.md)*

[Khairan](https://khairan.app) keeps your notes, transcribes your meetings and writes sourced summaries
of them, on your own computer. This repository installs it with [Homebrew](https://brew.sh).

```bash
brew install --cask khairan-app/tap/khairan
```

It needs an Apple Silicon Mac with macOS 14.2 or later. On Ubuntu and Debian, use the
[install script or the `.deb`](https://github.com/khairan-app/khairan/blob/main/docs/guide/installation.md).

You get `Khairan.app`, signed and notarized by Apple, and the `khairan` command. The speech models are
downloaded at the first meeting; Homebrew shows the command that downloads them right away. Then
open Khairan: `khairan doctor` says what is still missing.

## Khairan is already installed

Homebrew does not replace an app it did not install. When yours has the same version, this hands
it over to Homebrew, and your notes, settings and permissions stay as they are:

```bash
brew install --cask --adopt khairan-app/tap/khairan
```

## Updates

Khairan offers its own updates, and `brew upgrade` installs them too. Homebrew never quits Khairan,
since a meeting may be going on: quit it yourself before `brew upgrade`, then open it again.

## Uninstall

If you added Khairan to your AI agent, first run `khairan skill uninstall`, or the agent keeps looking
for it. Then:

```bash
brew uninstall --cask khairan          # the app and the command
brew uninstall --cask --zap khairan    # its caches and preferences too
```

**Your notes and your meetings are never removed.** They stay in `~/Library/Application Support/Khairan`
(`Steno` if you come from Sténo 1.x). To erase them, use Settings → Privacy → "Delete everything…"
before you uninstall.

## How this repository follows the releases

Every day, a workflow looks at the [latest release](https://github.com/khairan-app/khairan/releases/latest).
It takes the new checksum only from a list signed by the [release key](release-signers), installs and
removes the new version on a Mac, then updates the [cask](Casks/khairan.rb).

Something wrong with the installation? [Open an issue](https://github.com/khairan-app/khairan/issues)
in Khairan's repository.
