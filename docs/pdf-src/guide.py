"""fCLEANER, document « Guide de l'utilisateur » (FR | EN)."""
from socle_pdf import *

A, B, C, R = ("Démarrer", "Start"), ("Analyse et purge", "Scan and purge"), ("Règles", "Rules"), ("Réglages", "Settings")

d = Doc("guide", ("Guide de l'utilisateur", "User guide"), "cover-guide.jpg")
d.cover(("Installer l'appli, analyser un dossier, purger sans surprise et connaître chaque règle.",
         "Install the app, scan a folder, purge without surprises and know every rule."))
d.toc(art="toc-guide.jpg")

d.opener("1", ("Prise en main", "Getting started"), ("Installer fCLEANER et reconnaître la fenêtre.", "Install fCLEANER and find your way around the window."), "start.jpg", A)
d.add(title(A, ("Installation", "Installation")) +
      steps([("Téléchargez le zip sur Nexus Mods ou dans les releases GitHub, puis décompressez-le.", "Download the zip from Nexus Mods or the GitHub releases, then unzip it."),
             ("Placez <b>fCLEANER.app</b> dans votre dossier Applications.", "Move <b>fCLEANER.app</b> to your Applications folder."),
             ("Ouvrez l'appli. Il faut un Mac Apple Silicon sous macOS 15 Sequoia ou plus récent.", "Open the app. It needs an Apple Silicon Mac with macOS 15 Sequoia or later.")]) +
      h3(("Langue", "Language")) +
      text("fCLEANER suit la langue du Mac : français, anglais, italien ou espagnol, et l'anglais pour les autres. Le menu <b>Langue</b> change l'interface aussitôt.",
           "fCLEANER follows your Mac's language: English, French, Italian or Spanish, and English for any other. The <b>Language</b> menu switches the interface at once."), A)
d.add(title(("Fenêtre", "Window"), ("La fenêtre principale", "The main window")) +
      shot_marked("analyse", [(30, 21.5), (79, 21.5), (68, 35.7), (80, 56), (76.5, 88.6), (90.5, 88.6)],
                  [("Chemin du dossier : saisissez-le, collez-le ou choisissez-le.", "Folder path: type it, paste it or choose it."),
                   ("<b>Choisir un dossier</b>.", "<b>Choose a folder</b>."),
                   ("Progression : étape, pourcentage, compteurs, durée.", "Progress: step, percentage, counters, duration."),
                   ("Journal, dont le texte se sélectionne et se copie (⌘C).", "Log; its text can be selected and copied (⌘C)."),
                   ("<b>Purger les résidus</b>, actif après une analyse.", "<b>Purge leftovers</b>, enabled after a scan."),
                   ("<b>ANALYSER</b> (touche Retour).", "<b>SCAN</b> (Return key).")]), A)

d.opener("2", B, ("L'analyse montre, la purge supprime. La seconde n'est possible qu'après la première.",
                  "Scan shows, purge deletes. The second is only possible after the first."), "why.jpg", B, right=True)
d.add(title(B, ("Analyser", "Scanning")) +
      steps([("Cliquez sur <b>Choisir un dossier</b> et sélectionnez le dossier de jeu assemblé ou une collection de mods.", "Click <b>Choose a folder</b> and select the assembled game folder or a mod collection."),
             ("Cliquez sur <b>ANALYSER</b>. Les éléments sont comptés, puis examinés.", "Click <b>SCAN</b>. Items are counted, then checked."),
             ("Lisez le journal : <b>[DÉTECTÉ]</b> pour un fichier, <b>[DOSSIER DÉTECTÉ]</b> pour un dossier, avec le chemin et la taille.", "Read the log: <b>[DETECTED]</b> for a file, <b>[FOLDER DETECTED]</b> for a folder, with path and size.")]) +
      note(("Pendant le travail, <b>Interrompre</b> remplace ANALYSER. Une analyse interrompue ne laisse rien à purger.",
            "While a job runs, <b>Stop</b> replaces SCAN. A stopped scan leaves nothing to purge.")) +
      text("Les dossiers illisibles sont ignorés, et leur nombre est indiqué dans le journal. Changer de dossier retire la purge jusqu'à la prochaine analyse.",
           "Unreadable folders are skipped and counted in the log. Changing the folder disables Purge until you scan again."), B)
d.add(title(B, ("Purger", "Purging")) +
      steps([("Cliquez sur <b>Purger les résidus</b>.", "Click <b>Purge leftovers</b>."),
             ("La fenêtre de confirmation rappelle le nombre de fichiers et de dossiers. <b>Annuler</b> est le bouton par défaut.", "The confirmation shows how many files and folders were found. <b>Cancel</b> is the default button."),
             ("Cliquez sur <b>Supprimer</b>. Le journal note chaque <b>[SUPPRIMÉ]</b> et chaque <b>[ERREUR]</b>.", "Click <b>Delete</b>. The log records each <b>[DELETED]</b> and each <b>[ERROR]</b>.")]) +
      shot("purge", ("Fin de purge (exemple) : nombre d'éléments et place libérée.", "End of a purge (example): item counts and space freed.")) +
      note(("Suppression définitive, sans Corbeille, et limitée à la liste analysée. Ce qui est apparu ou a changé depuis reste en place, noté <b>[CONSERVÉ]</b>.",
            "Deletion is permanent, with no Trash, and limited to the scanned list. Anything new or changed since then stays, marked <b>[KEPT]</b>.")), B)
d.add(title(B, ("Arrêt et erreurs", "Stopping and errors")) +
      cards([("Interrompre une purge", "L'arrêt se fait entre deux éléments. Ce qui est déjà supprimé le reste, et l'état indique combien.",
              "Stopping a purge", "It stops between two items. What is already deleted stays deleted, and the status line says how much."),
             ("Fermer la fenêtre", "Pendant un travail, fCLEANER l'arrête proprement puis quitte.",
              "Closing the window", "During a job, fCLEANER stops it cleanly, then quits."),
             ("Éléments en échec", "Ils sont comptés et signalés. Vérifiez qu'ils ne sont ni ouverts ni protégés, puis relancez l'analyse.",
              "Failed items", "They are counted and reported. Check that they are not open or protected, then scan again."),
             ("Liens symboliques", "Ils ne sont jamais suivis. Un lien ciblé est supprimé seul, sa cible reste intacte.",
              "Symbolic links", "They are never followed. A matched link is removed by itself and its target is left alone.")]), B)

d.opener("3", ("Ce qui est ciblé", "What gets targeted"), ("Huit familles de noms, sans tenir compte des majuscules.", "Eight families of names, ignoring upper and lower case."), "rules.jpg", C)
d.add(title(C, ("Les règles de filtrage", "Filtering rules")) +
      table((["Famille", "Noms"], ["Family", "Names"]),
            [(["Système", "thumbs.db, desktop.ini, .DS_Store"], ["System", "thumbs.db, desktop.ini, .DS_Store"]),
             (["Mod Organizer 2", "*.mohidden (fichiers et dossiers)"], ["Mod Organizer 2", "*.mohidden (files and folders)"]),
             (["xEdit", "*.modgroups, modgroups.json, dossiers modgroups"], ["xEdit", "*.modgroups, modgroups.json, modgroups folders"]),
             (["Vortex, Nexus", "vortex.deployment.json, folder_managed_by_vortex, *.vortex_backup*, *.vortex_lnk, collection.json, collection.meta, dossiers __vortex_* et .vortex_staging ; collection.json et manifest.json à la racine d'un mod"],
              ["Vortex, Nexus", "vortex.deployment.json, folder_managed_by_vortex, *.vortex_backup*, *.vortex_lnk, collection.json, collection.meta, __vortex_* and .vortex_staging folders; collection.json and manifest.json at the root of a mod"]),
             (["Sauvegardes et copies", "*.bak, *.tmp, *.crdownload, noms finissant par « - copy », « - copie », « - copia » (fichiers et dossiers), copies au nom mal encodé (« - ©.* »)"],
              ["Backups and copies", "*.bak, *.tmp, *.crdownload, names ending in “ - copy”, “ - copie”, “ - copia” (files and folders), copies with a badly encoded name (“ - ©.*”)"]),
             (["Bureautique", "*.doc, *.docx, *.rtf, *.odt"], ["Office", "*.doc, *.docx, *.rtf, *.odt"]),
             (["Graphisme et essais", "*.psd, *.xcf, *.pdn, dummy texture.dds, faketexture.dds"], ["Graphics and tests", "*.psd, *.xcf, *.pdn, dummy texture.dds, faketexture.dds"]),
             (["Notices", "readme, read_me, read me, lisezmoi, lisez_moi, lisez moi, instruction(s), changelog, license, licence, eula, copying, en .txt ou .md"],
              ["Docs", "readme, read_me, read me, lisezmoi, lisez_moi, lisez moi, instruction(s), changelog, license, licence, eula, copying, as .txt or .md"])]) +
      note(("La racine d'un mod : le dossier analysé, Data, un sous-dossier direct (hors meshes, textures, SKSE…) ou un mod rangé dans « mods ». Les autres fichiers .txt sont conservés. Une notice n'est visée que si son nom est exactement celui-là : « SkyUI readme.txt » reste.",
            "A mod root is the scanned folder, Data, a direct subfolder (not meshes, textures, SKSE…) or a mod stored in “mods”. All other .txt files are kept. A readme is matched only when that is its whole name: “SkyUI readme.txt” stays.")), C)
d.add(title(C, ("Dans l'appli", "In the app")) +
      shot("regles", ("Bouton « Règles de filtrage » : la liste complète, à faire défiler.", "The Filtering rules button: the full list, scroll to read it."), width="100mm"), C)

d.opener("4", R, ("Apparence, lisibilité et mises à jour, appliquées aussitôt.", "Appearance, readability and updates, applied at once."), "start.jpg", R, right=True)
d.add(title(R, ("La fenêtre Réglages", "The Settings window")) +
      shot("reglages", ("Menu fCLEANER, Réglages… (⌘,).", "fCLEANER menu, Settings… (⌘,)."), width="104mm") +
      bullets([("Thème clair, sombre (par défaut) ou automatique.", "Light, dark (default) or automatic theme."),
               ("Taille de l'interface de 90 à 150 % (⌥ +, ⌥ −, ⌥ 0), selon la taille de l'écran.", "Interface size from 90 to 150 % (⌥ +, ⌥ −, ⌥ 0), as far as the screen allows."),
               ("Police très lisible et taille du texte.", "Highly legible font and text size.")]), R)
d.add(title(R, ("Mises à jour", "Updates")) +
      text("fCLEANER cherche une nouvelle version sur GitHub une fois par jour. Il vérifie sa signature et sa notarisation avant de l'installer, jamais pendant une analyse ou une purge.",
           "fCLEANER looks for a new version on GitHub once a day. It checks the signature and notarization before installing, and never installs during a scan or a purge.") +
      bullets([("L'installation automatique se désactive dans les Réglages.", "Automatic install can be turned off in Settings."),
               ("La recherche manuelle se trouve dans le menu fCLEANER.", "You can also check by hand from the fCLEANER menu."),
               ("La fenêtre À propos indique la version et l'état des mises à jour.", "The About window shows the version and whether automatic updates are on.")]), R)

d.chapter("5", ("Licence et soutien", "License and support"))
d.add(title(("Licence", "License"), ("Libre et gratuit", "Free and open source")) +
      identity("fCLEANER fait partie du Skyrim Mac Toolkit.", "fCLEANER is part of the Skyrim Mac Toolkit.") +
      text("Licence MIT, sans garantie. Aide : discord.gg/jRS4rvynx6. Code et bogues : github.com/starbudweiser/fCLEANER.",
           "MIT license, no warranty. Help: discord.gg/jRS4rvynx6. Code and bugs: github.com/starbudweiser/fCLEANER."),
      ("Licence", "License"))
