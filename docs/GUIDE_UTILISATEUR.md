# fCLEANER : guide de l'utilisateur

Version 2.1.1. fCLEANER retire d'une installation de mods aplatie les fichiers que le jeu n'utilise jamais. Il fait partie du Skyrim Mac Toolkit.

La suppression est définitive : rien ne passe par la Corbeille. Gardez une sauvegarde de votre modlist.

## Installation

Il faut un Mac Apple Silicon sous macOS 15 Sequoia ou plus récent.

1. Téléchargez le zip sur Nexus Mods ou dans les [releases GitHub](https://github.com/starbudweiser/fCLEANER/releases/latest), puis décompressez-le.
2. Placez `fCLEANER.app` dans votre dossier Applications et ouvrez-la.

L'appli suit la langue du Mac (français, anglais, italien ou espagnol ; anglais sinon). Le menu **Langue** permet d'en choisir une autre.

## Analyser

![Analyse d'un dossier d'essai](img/analyse-fr.png)

1. Cliquez sur **Choisir un dossier** (ou saisissez son chemin) et désignez le dossier de jeu assemblé ou une collection de mods.
2. Cliquez sur **ANALYSER** (touche Retour). Rien n'est modifié.
3. Lisez le journal : `[DÉTECTÉ]` pour un fichier, `[DOSSIER DÉTECTÉ]` pour un dossier, avec le chemin et la taille. Le texte se copie avec ⌘C.

**Interrompre** arrête l'analyse, qui ne laisse alors rien à purger. Les dossiers illisibles sont ignorés et comptés dans le journal.

## Purger

1. Cliquez sur **Purger les résidus**, disponible après une analyse qui a trouvé quelque chose.
2. Vérifiez les nombres dans la confirmation, puis cliquez sur **Supprimer**. **Annuler** est le bouton par défaut.
3. Le journal note chaque `[SUPPRIMÉ]` et chaque `[ERREUR]`. À la fin, le panneau indique la place libérée.

![Fin de purge](img/purge-fr.png)

- La purge ne supprime que la liste analysée et annoncée. Ce qui est apparu ou a changé depuis reste en place, noté `[CONSERVÉ]` ; relancez l'analyse.
- **Interrompre** arrête entre deux éléments ; ce qui est déjà supprimé le reste.
- Si vous fermez la fenêtre pendant un travail, fCLEANER l'arrête proprement puis quitte.
- En cas d'échec sur un élément, vérifiez qu'il n'est ni ouvert ni protégé.

## Ce qui est ciblé

La reconnaissance porte sur le nom seul, sans tenir compte des majuscules.

| Famille | Noms |
| --- | --- |
| Système | `thumbs.db`, `desktop.ini`, `.DS_Store` |
| Mod Organizer 2 | `*.mohidden` (fichiers et dossiers) |
| xEdit | `*.modgroups`, `modgroups.json`, dossiers `modgroups` |
| Vortex, Nexus | `vortex.deployment.json`, `folder_managed_by_vortex`, `*.vortex_backup*`, `*.vortex_lnk`, `collection.json`, `collection.meta`, dossiers `__vortex_*` et `.vortex_staging` ; `collection.json` et `manifest.json` à la racine d'un mod |
| Sauvegardes et copies | `*.bak`, `*.tmp`, `*.crdownload`, noms finissant par ` - copy`, ` - copie`, ` - copia` ; copies au nom mal encodé (` - ©.*`) |
| Bureautique | `*.doc`, `*.docx`, `*.rtf`, `*.odt` |
| Graphisme et essais | `*.psd`, `*.xcf`, `*.pdn`, `dummy texture.dds`, `faketexture.dds` |
| Notices et licences | `readme`, `read_me`, `read me`, `lisezmoi`, `lisez_moi`, `lisez moi`, `instruction(s)`, `changelog`, `license`, `licence`, `eula`, `copying`, en `.txt` ou `.md` |

- Un dossier ciblé est supprimé avec ce qu'il contenait à l'analyse.
- La racine d'un mod : le dossier analysé, `Data`, un sous-dossier direct (hors `meshes`, `textures`, `SKSE`…) ou un mod rangé dans `mods`.
- Les autres fichiers `.txt` sont conservés ; `SkyUI readme.txt` reste, car seul le nom exact est visé.
- Les liens symboliques ne sont jamais suivis. Un lien ciblé est supprimé seul, sa cible reste intacte.

Le bouton **Règles de filtrage** affiche la liste dans l'appli.

![Règles de filtrage](img/regles-fr.png)

## Réglages (⌘,)

![Réglages](img/reglages-fr.png)

- Thème clair, sombre (par défaut) ou automatique.
- Taille de l'interface de 90 à 150 % (⌥ +, ⌥ −, ⌥ 0), selon la taille de l'écran.
- Police très lisible (Atkinson Hyperlegible Next) et taille du texte.
- Mises à jour automatiques, activées par défaut.

## Mises à jour

fCLEANER cherche une nouvelle version sur GitHub une fois par jour. Il vérifie sa signature et sa notarisation avant de l'installer, jamais pendant un traitement. La recherche manuelle se trouve dans le menu de l'appli.

## Aide

[Discord du Skyrim Mac Toolkit](https://discord.gg/jRS4rvynx6) · [signaler un bogue](https://github.com/starbudweiser/fCLEANER/issues). Licence MIT, en l'état et sans garantie.
