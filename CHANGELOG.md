# Changelog — fCLEANER

Notes de version / release notes (EN + FR). Translations in IT and ES: see the Nexus Mods page.

## Unreleased

**English**

- After a purge, the progress panel now shows the space actually freed (it still read "to reclaim").
- Purge now deletes only what the scan listed and the confirmation announced; anything added or changed since then is kept.
- `collection.json` and `manifest.json` are only targeted at the root of a mod.
- Sizes use your language's decimal separator.
- The filtering rules now mention copies with a badly encoded name.

**Français**

- Après une purge, le panneau de progression indique la place réellement libérée (il affichait encore « à récupérer »).
- La purge ne supprime plus que ce que l'analyse a listé et que la confirmation a annoncé ; ce qui a été ajouté ou modifié depuis est conservé.
- `collection.json` et `manifest.json` ne sont visés qu'à la racine d'un mod.
- Les tailles utilisent le séparateur décimal de la langue.
- Les règles de filtrage mentionnent les copies au nom mal encodé.

## 2.1.1

**English**

- Automatic updates are now installed on their own (new "Install updates automatically" setting in the Settings window, on by default). The About window shows its state.
- The title bar is now part of the interface: one band with the window buttons and the centred app logo, no more double bar.
- New Settings window (⌘,): theme (light, dark, auto), interface size (90 to 150 %, ⌥ +, ⌥ −, ⌥ 0), highly legible font and text size.
- Larger progress bar, and a 36 pt percentage centred next to it. Description text is justified.

**Français**

- Les mises à jour s'installent désormais toutes seules (nouveau réglage « Installer les mises à jour automatiquement » dans la fenêtre Réglages, activé par défaut). La fenêtre À propos en indique l'état.
- La barre de titre est intégrée à l'interface : un seul bandeau avec les boutons de fenêtre et le logo centré, plus de double barre.
- Nouvelle fenêtre Réglages (⌘,) : thème (clair, sombre, auto), taille de l'interface (90 à 150 %, ⌥ +, ⌥ −, ⌥ 0), police très lisible et taille du texte.
- Barre de progression plus épaisse, pourcentage de 36 pt centré à côté. Texte de description justifié.

## 2.1.0

**English**

- Progress bar with a percentage while scanning or purging, with live counters (files, folders, size) and the duration at the end.
- New "Stop" button to interrupt a scan or a purge cleanly. A stopped scan leaves nothing to purge.
- Larger app name, vector icon instead of an emoji, flat panels, and a taller log area.

**Français**

- Barre de progression avec pourcentage pendant l'analyse et la purge, avec compteurs en direct (fichiers, dossiers, taille) et durée à la fin.
- Nouveau bouton « Interrompre » pour arrêter proprement une analyse ou une purge. Une analyse interrompue ne laisse rien à purger.
- Nom de l'appli plus grand, icône vectorielle à la place d'un emoji, panneaux plats et journal plus haut.

## 2.0.0

**English**

- Version number aligned across the Skyrim Mac Toolkit: every app of the kit is now a native Swift app, at version 2.0.0.

**Français**

- Numéro de version commun à tout le Skyrim Mac Toolkit : toutes les applis du kit sont désormais des applis Swift natives, en version 2.0.0.

## 1.3.0

**English**

- Signed with a Developer ID and notarized by Apple: macOS now opens the app without a security warning.
- Rewritten as a native Swift app (no more Python/PyInstaller): same rules, same messages, same look. No more generic PyInstaller launcher, which antivirus scanners tend to flag.
- The first letter of the app's name now uses the colour of its logo everywhere it appears.
- Version number aligned across the Skyrim Mac Toolkit.

**Français**

- Signée avec un certificat Developer ID et notarisée par Apple : macOS ouvre désormais l'appli sans avertissement de sécurité.
- Réécrite en appli Swift native (plus de Python ni de PyInstaller) : mêmes règles, mêmes messages, même aspect. Plus de lanceur PyInstaller générique, souvent signalé par les antivirus.
- La première lettre du nom de l'appli prend la couleur de son logo partout où il est écrit.
- Numéro de version commun à tout le Skyrim Mac Toolkit.

<!-- gen_changelogs : entrées ci-dessous conservées -->

## 1.0.0

First public release. / Première version publique.
