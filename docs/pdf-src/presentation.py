"""fCLEANER, document « Présentation » (FR | EN)."""
from socle_pdf import *

P, F, E_ = ("Présentation", "Overview"), ("Fonctionnement", "How it works"), ("En bref", "At a glance")

d = Doc("presentation", P, "cover-presentation.jpg")
d.cover(("Retirer d'une installation de mods aplatie les fichiers que le jeu n'utilise jamais, après avoir vu la liste.",
         "Remove the files the game never uses from a flattened mod setup, after reading the list."))
d.toc(art="toc-presentation.jpg")

d.opener("1", ("Pourquoi fCLEANER", "Why fCLEANER"),
         ("Quand on aplatit une liste de mods, à la main ou avec mO2FLATTENER, le dossier du jeu garde des métadonnées, des sauvegardes, des copies, des sources graphiques et des lisez-moi.",
          "Once a mod list is flattened, by hand or with mO2FLATTENER, the game folder still holds metadata, backups, copies, graphic sources and readmes."),
         "why.jpg", P)
d.add(title(P, ("Ce que fait fCLEANER", "What fCLEANER does")) +
      cards([("Analyser d'abord", "L'analyse est une simulation. Rien n'est modifié, et chaque élément détecté apparaît dans le journal avec son chemin et sa taille.",
              "Scan first", "A scan is a dry run. Nothing changes, and every item found is written to the log with its path and size."),
             ("Purger sur demande", "La purge n'est proposée qu'après une analyse qui a trouvé quelque chose, et une confirmation la précède.",
              "Purge when you ask", "Purge is offered only after a scan that found something, and you confirm before it starts."),
             ("Suivre et interrompre", "Pourcentage, compteurs en direct, durée à la fin. Le bouton Interrompre arrête proprement le travail.",
              "Follow and stop", "Percentage, live counters and the duration at the end. The Stop button ends the job cleanly."),
             ("Quatre langues", "Français, anglais, italien et espagnol. L'appli suit la langue du Mac, et le menu Langue permet d'en choisir une autre.",
              "Four languages", "English, French, Italian and Spanish. The app follows your Mac's language, and the Language menu lets you pick another.")]),
      P)
d.add(title(("Fenêtre", "Window"), ("Après une analyse", "After a scan")) +
      shot("analyse", ("Analyse d'un dossier d'essai fictif.", "Scan of a made-up test folder.")), P)

d.opener("2", ("Comment ça marche", "How it works"),
         ("Choisir un dossier, l'analyser, lire la liste, puis purger.",
          "Choose a folder, scan it, read the list, then purge."),
         "start.jpg", F, right=True)
d.add(title(F, ("En quatre étapes", "In four steps")) +
      steps([("<b>Choisir le dossier</b> du jeu assemblé, ou une collection de mods.", "<b>Choose the folder</b>: the assembled game folder, or a mod collection."),
             ("<b>Analyser.</b> Le dossier et ses sous-dossiers sont parcourus sans rien modifier.", "<b>Scan.</b> The folder and its subfolders are walked without changing anything."),
             ("<b>Lire le journal</b> et vérifier que tout ce qui est listé peut partir.", "<b>Read the log</b> and check that everything listed can go."),
             ("<b>Purger les résidus</b> et confirmer.", "<b>Purge leftovers</b> and confirm.")]) +
      note(("La suppression est définitive : rien ne passe par la Corbeille. Gardez une sauvegarde de votre modlist.",
            "Deletion is permanent: nothing goes to the Trash. Keep a backup of your modlist.")), F)

d.opener("3", E_,
         ("La fiche technique et les limites.", "Technical facts and limits."),
         "rules.jpg", E_)
d.add(title(E_, ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Version", "2.1.1 · licence MIT"], ["Version", "2.1.1 · MIT license"]),
             (["Système", "macOS 15 Sequoia ou plus récent, Apple Silicon"], ["System", "macOS 15 Sequoia or later, Apple Silicon"]),
             (["Appli", "native, écrite en Swift, signée et notarisée par Apple"], ["App", "native Swift, signed and notarized by Apple"]),
             (["Langues", "français, anglais, italien, espagnol"], ["Languages", "English, French, Italian, Spanish"]),
             (["Mises à jour", "vérification une fois par jour sur GitHub, installation automatique désactivable"], ["Updates", "checked once a day on GitHub, automatic install can be turned off"])]) +
      h3(("Les limites", "Limits")) +
      bullets([("Les éléments sont reconnus à leur nom, jamais à leur contenu.", "Items are matched by name, never by content."),
               ("Un dossier ciblé est supprimé avec ce qu'il contenait à l'analyse.", "A matched folder is deleted with what it held at scan time."),
               ("Il n'y a ni annulation ni liste d'exceptions.", "There is no undo and no exclusion list.")]), E_)

d.chapter("4", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("fCLEANER fait partie du Skyrim Mac Toolkit.", "fCLEANER is part of the Skyrim Mac Toolkit.") +
      text("fCLEANER est publié sous <b>licence MIT</b>, en l'état et sans garantie. Code source : <b>github.com/starbudweiser/fCLEANER</b>.",
           "fCLEANER is released under the <b>MIT license</b>, as is and without warranty. Source code: <b>github.com/starbudweiser/fCLEANER</b>.", tags=True) +
      note(("Aide et communauté : Discord du Skyrim Mac Toolkit, discord.gg/jRS4rvynx6. Bogues : GitHub Issues.",
            "Help and community: Skyrim Mac Toolkit Discord, discord.gg/jRS4rvynx6. Bugs: GitHub Issues.")),
      ("Licence", "License"))
