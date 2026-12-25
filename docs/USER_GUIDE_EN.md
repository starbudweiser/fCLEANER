# fCLEANER: user guide

Version 2.1.1. fCLEANER removes the files the game never uses from a flattened mod setup. It is part of the Skyrim Mac Toolkit.

Deletion is permanent: nothing goes to the Trash. Keep a backup of your modlist.

## Installation

You need an Apple Silicon Mac with macOS 15 Sequoia or later.

1. Download the zip from Nexus Mods or the [GitHub releases](https://github.com/starbudweiser/fCLEANER/releases/latest), then unzip it.
2. Move `fCLEANER.app` to your Applications folder and open it.

The app follows your Mac's language (English, French, Italian or Spanish; English otherwise). The **Language** menu lets you pick another.

## Scanning

![Scan of a test folder](img/analyse-en.png)

1. Click **Choose a folder** (or type its path) and pick the assembled game folder or a mod collection.
2. Click **SCAN** (Return key). Nothing is changed.
3. Read the log: `[DETECTED]` for a file, `[FOLDER DETECTED]` for a folder, with path and size. Copy the text with ⌘C.

**Stop** interrupts the scan, which then leaves nothing to purge. Unreadable folders are skipped and counted in the log.

## Purging

1. Click **Purge leftovers**, available after a scan that found something.
2. Check the numbers in the confirmation, then click **Delete**. **Cancel** is the default button.
3. The log records each `[DELETED]` and each `[ERROR]`. When it ends, the panel shows the space freed.

![End of a purge](img/purge-en.png)

- Purge deletes only the list you scanned and confirmed. Anything new or changed since then stays, marked `[KEPT]`; run the scan again.
- **Stop** interrupts between two items; what is already deleted stays deleted.
- If you close the window during a job, fCLEANER stops it cleanly, then quits.
- If an item fails, check that it is not open or protected.

## What gets targeted

Matching uses the name only and ignores upper and lower case.

| Family | Names |
| --- | --- |
| System | `thumbs.db`, `desktop.ini`, `.DS_Store` |
| Mod Organizer 2 | `*.mohidden` (files and folders) |
| xEdit | `*.modgroups`, `modgroups.json`, `modgroups` folders |
| Vortex, Nexus | `vortex.deployment.json`, `folder_managed_by_vortex`, `*.vortex_backup*`, `*.vortex_lnk`, `collection.json`, `collection.meta`, `__vortex_*` and `.vortex_staging` folders; `collection.json` and `manifest.json` at the root of a mod |
| Backups and copies | `*.bak`, `*.tmp`, `*.crdownload`, names ending in ` - copy`, ` - copie`, ` - copia`; copies with a badly encoded name (` - ©.*`) |
| Office | `*.doc`, `*.docx`, `*.rtf`, `*.odt` |
| Graphics and tests | `*.psd`, `*.xcf`, `*.pdn`, `dummy texture.dds`, `faketexture.dds` |
| Docs and licenses | `readme`, `read_me`, `read me`, `lisezmoi`, `lisez_moi`, `lisez moi`, `instruction(s)`, `changelog`, `license`, `licence`, `eula`, `copying`, as `.txt` or `.md` |

- A matched folder is deleted with what it held at scan time.
- A mod root is the scanned folder, `Data`, a direct subfolder (not `meshes`, `textures`, `SKSE`…) or a mod stored in `mods`.
- All other `.txt` files are kept; `SkyUI readme.txt` stays, because only the exact name is matched.
- Symbolic links are never followed. A matched link is removed by itself and its target is left alone.

The **Filtering rules** button shows the list in the app.

![Filtering rules](img/regles-en.png)

## Settings (⌘,)

![Settings](img/reglages-en.png)

- Light, dark (default) or automatic theme.
- Interface size from 90 to 150 % (⌥ +, ⌥ −, ⌥ 0), as far as the screen allows.
- Highly legible font (Atkinson Hyperlegible Next) and text size.
- Automatic updates, on by default.

## Updates

fCLEANER looks for a new version on GitHub once a day. It checks the signature and notarization before installing, never during a job. You can also check by hand from the app menu.

## Help

[Skyrim Mac Toolkit Discord](https://discord.gg/jRS4rvynx6) · [report a bug](https://github.com/starbudweiser/fCLEANER/issues). MIT License, as is and without warranty.
