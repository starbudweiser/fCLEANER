<p align="center"><img src="assets/icon.png" width="128" alt="fCLEANER"></p>

# fCLEANER

[![Listed on OpenMacApps](https://openmacapps.com/badge.svg)](https://openmacapps.com/apps/fcleaner/) [![Latest release](https://img.shields.io/github/v/release/starbudweiser/fCLEANER)](https://github.com/starbudweiser/fCLEANER/releases/latest) [![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

**Cleans the leftovers of a flattened mod setup: metadata, backups, duplicates, sources, readmes…**

🇬🇧 English · 🇫🇷 [Français](#français)

## About

fCLEANER scans a folder for assembly leftovers (OS caches, MO2/Vortex/xEdit metadata, backups, duplicates, office documents, graphic sources, readmes and licenses) and purges them on request. By Starbudweiser & Claude Code (Anthropic). MIT License, © 2026 Starbudweiser. Provided as is, without warranty of any kind. See **About fCLEANER** in the app menu.

🍏 **Native Mac app written in Swift, signed and notarized by Apple.**

After flattening a mod list (with mO2FLATTENER or by hand), the game folder is full of files the game never uses. fCLEANER scans a folder, shows what would be removed (dry run) and purges it only when you ask.

## Features

- **Scan** first (dry run): nothing is deleted, the full list is shown with sizes.
- **Progress bar with a percentage** while scanning or purging, with live counters (files, folders, size) and the duration at the end.
- **Stop** button to interrupt a scan or a purge cleanly. A stopped scan leaves nothing to purge.
- Removes OS caches (thumbs.db, desktop.ini, .DS_Store) and MO2 hidden files (`*.mohidden`).
- Removes xEdit modgroups and Vortex / Nexus collection metadata and staging leftovers (`collection.json` and `manifest.json` only at the root of a mod).
- **Purge deletes only what the scan listed**: anything added or changed since then is kept.
- Removes backups and temporary files (`*.bak`, `*.tmp`, `* - copy.*`), office documents and graphic sources (.psd, .xcf, .pdn).
- Removes readmes, changelogs and licenses.
- Built-in **filtering rules** window listing everything that is targeted.
- Interface in **English, French, Italian and Spanish** (follows your Mac's language; can be changed in the app).
- **Settings** (⌘,): light, dark or automatic theme, interface size from 90 to 150 % (⌥ +, ⌥ −, ⌥ 0), highly legible font and text size.

### What's new in 2.1

- Progress bar with a percentage, live counters and a Stop button.
- New Settings window (⌘,): theme, interface size, highly legible font and text size.
- Updates now install on their own (can be turned off in Settings).
- The title bar is part of the interface: one band with the window buttons and the centred logo.

### Screenshots

![Dry-run scan of a mods folder, with the progress bar](docs/screenshots/02_scan.png)
*Dry-run scan of a mods folder*

## Install

**[Download the latest notarized release](https://github.com/starbudweiser/fCLEANER/releases/latest)** · requires **macOS 15 Sequoia** or later on Apple Silicon.

### Requirements

A Mac with **Apple Silicon** (M1 or later), **macOS 15 Sequoia** or later. Native Mac app written in Swift and notarized by Apple: no Python, no Wine, no virtual machine needed.

### Installation

1. Download the zip from Nexus Mods (or from the GitHub releases) and unzip it.
2. Move **fCLEANER.app** to your **Applications** folder.

### How to use

1. Click **Choose a folder** and select the assembled game folder (or a mods collection).
2. Click **SCAN** and follow the progress bar, then read the log. **Stop** interrupts it.
3. If the list is right, click **Purge leftovers** (available after a scan that found something) and confirm.

### Updates

The app checks once a day whether a newer release exists on GitHub and installs it by itself after checking its signature and notarization; never while an operation is running. You can turn automatic install off in **Settings** (⌘,) and look for updates by hand from the app menu. The full history is in [CHANGELOG.md](CHANGELOG.md).

## Build

Requires Xcode (Swift 6). From the repository folder:

```bash
./build_app.sh
```

## Languages

English, French, Spanish and Italian. The app follows your Mac's preferred language automatically (English if it is none of these four).

## Support

💬 Help and community: [Skyrim Mac Toolkit Discord](https://discord.gg/jRS4rvynx6) · bug reports: [GitHub Issues](https://github.com/starbudweiser/fCLEANER/issues).

### FAQ

**Is the purge reversible?**  
No: deleted files are not moved to the Trash. Always read the scan first, and keep a backup of your modlist.

## License

Released under the **MIT License**: free to use, modify and share. Part of the **Skyrim Mac Toolkit**, a set of modding tools built for Skyrim players on Mac. See [LICENSE](LICENSE).

---

## Français

**Nettoie les résidus d'une installation de mods aplatie : métadonnées, sauvegardes, doublons, sources, lisez-moi…**

🍏 *Appli Mac native écrite en Swift, signée et notarisée par Apple.*

💬 Aide et communauté : [Discord du Skyrim Mac Toolkit](https://discord.gg/jRS4rvynx6)

### À quoi ça sert

Après l'aplatissement d'une liste de mods (avec mO2FLATTENER ou à la main), le dossier du jeu est plein de fichiers que le jeu n'utilise jamais. fCLEANER analyse un dossier, montre ce qui serait supprimé (simulation) et ne purge que sur demande.

### Fonctions

- **Analyse** d'abord (simulation) : rien n'est supprimé, la liste complète s'affiche avec les tailles.
- **Barre de progression avec pourcentage** pendant l'analyse et la purge, avec compteurs en direct (fichiers, dossiers, taille) et durée à la fin.
- Bouton **Interrompre** pour arrêter proprement une analyse ou une purge. Une analyse interrompue ne laisse rien à purger.
- Supprime les caches système (thumbs.db, desktop.ini, .DS_Store) et les fichiers masqués de MO2 (`*.mohidden`).
- Supprime les modgroups xEdit et les métadonnées et restes de staging des collections Vortex / Nexus (`collection.json` et `manifest.json` seulement à la racine d'un mod).
- **La purge ne supprime que ce que l'analyse a listé** : ce qui a été ajouté ou modifié depuis est conservé.
- Supprime les sauvegardes et fichiers temporaires (`*.bak`, `*.tmp`, `* - copie.*`), les documents bureautiques et les sources graphiques (.psd, .xcf, .pdn).
- Supprime les lisez-moi, journaux de modifications et licences.
- Fenêtre **Règles de filtrage** qui liste tout ce qui est ciblé.
- Interface en **français, anglais, italien et espagnol** (suit la langue du Mac ; modifiable dans l'appli).
- **Réglages** (⌘,) : thème clair, sombre ou automatique, taille de l'interface de 90 à 150 % (⌥ +, ⌥ −, ⌥ 0), police très lisible et taille du texte.

### Nouveautés de la 2.1

- Barre de progression avec pourcentage, compteurs en direct et bouton Interrompre.
- Nouvelle fenêtre Réglages (⌘,) : thème, taille de l'interface, police très lisible et taille du texte.
- Les mises à jour s'installent désormais toutes seules (désactivable dans les Réglages).
- La barre de titre fait partie de l'interface : un seul bandeau avec les boutons de fenêtre et le logo centré.

### Mises à jour

L'appli vérifie une fois par jour si une version plus récente existe sur GitHub et l'installe toute seule après avoir vérifié sa signature et sa notarisation ; jamais pendant une opération en cours. L'installation automatique se désactive dans les **Réglages** (⌘,) et la recherche manuelle se lance depuis le menu de l'appli. L'historique complet est dans [CHANGELOG.md](CHANGELOG.md).

### Captures d'écran

![Analyse simulée d'un dossier de mods, avec la barre de progression](docs/screenshots/02_scan.png)
*Analyse simulée d'un dossier de mods*

### Configuration requise

Un Mac **Apple Silicon** (M1 ou plus récent), **macOS 15 Sequoia** ou plus récent. Appli Mac native écrite en Swift et notarisée par Apple : ni Python, ni Wine, ni machine virtuelle.

### Installation

1. Téléchargez le zip sur Nexus Mods (ou dans les releases GitHub) et décompressez-le.
2. Placez **fCLEANER.app** dans votre dossier **Applications**.

### Utilisation

1. Cliquez sur **Choisir un dossier** et sélectionnez le dossier de jeu assemblé (ou une collection de mods).
2. Cliquez sur **ANALYSER**, suivez la barre de progression puis lisez le journal. **Interrompre** l'arrête.
3. Si la liste convient, cliquez sur **Purger les résidus** (disponible après une analyse qui a trouvé quelque chose) et confirmez.

### Questions fréquentes

**La purge est-elle réversible ?**  
Non : les fichiers supprimés ne vont pas dans la Corbeille. Lisez toujours l'analyse d'abord et gardez une sauvegarde de votre modlist.

### Compiler depuis les sources

Nécessite Xcode (Swift 6). Depuis le dossier du dépôt :

```bash
./build_app.sh
```

### Licence

Publié sous **licence MIT** : libre d'utilisation, de modification et de partage. Fait partie du **Skyrim Mac Toolkit**, un ensemble d'outils de modding pensés pour les joueurs de Skyrim sur Mac.
