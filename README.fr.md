# Khairan avec Homebrew

*[English](README.md) · Français*

[Khairan](https://khairan.app) garde vos notes, transcrit vos réunions et en tire des comptes rendus
sourcés, sur votre ordinateur. Ce dépôt l’installe avec [Homebrew](https://brew.sh/fr/).

```bash
brew install --cask khairan-app/tap/khairan
```

Il faut un Mac Apple Silicon avec macOS 14.2 ou plus récent. Sous Ubuntu et Debian, prenez le
[script d’installation ou le `.deb`](https://github.com/khairan-app/khairan/blob/main/docs/guide/installation.fr.md).

Vous obtenez `Khairan.app`, signée et notarisée par Apple, et la commande `khairan`. Les modèles de
transcription se téléchargent à la première réunion ; Homebrew affiche la commande pour les
télécharger tout de suite. Ouvrez ensuite Khairan : `khairan doctor` dit ce qui manque encore.

## Khairan est déjà installé

Homebrew ne remplace pas une app qu’il n’a pas installée. Si la vôtre a la même version, cette
commande la lui confie, sans toucher à vos notes, à vos réglages ni à vos autorisations :

```bash
brew install --cask --adopt khairan-app/tap/khairan
```

## Mises à jour

Khairan propose ses propres mises à jour, et `brew upgrade` les installe aussi. Homebrew ne ferme
jamais Khairan, car une réunion peut être en cours : quittez-le vous-même avant `brew upgrade`, puis
ouvrez-le à nouveau.

## Désinstaller

Si vous avez ajouté Khairan à votre agent IA, lancez d’abord `khairan skill uninstall`, sinon l’agent
continue de le chercher. Ensuite :

```bash
brew uninstall --cask khairan          # l’app et la commande
brew uninstall --cask --zap khairan    # ses caches et ses préférences aussi
```

**Vos notes et vos réunions ne sont jamais supprimées.** Elles restent dans
`~/Library/Application Support/Khairan` (`Steno` si vous venez de Sténo 1.x). Pour les effacer, passez
par Réglages → Confidentialité → « Tout supprimer… » avant de désinstaller.

## Comment ce dépôt suit les versions

Chaque jour, une tâche automatique regarde la [dernière version](https://github.com/khairan-app/khairan/releases/latest).
Elle ne prend la nouvelle somme de contrôle que dans une liste signée par la [clé de publication](release-signers),
installe et désinstalle la nouvelle version sur un Mac, puis met à jour le [cask](Casks/khairan.rb).

Un problème d’installation ? [Ouvrez un ticket](https://github.com/khairan-app/khairan/issues) dans le
dépôt de Khairan.
