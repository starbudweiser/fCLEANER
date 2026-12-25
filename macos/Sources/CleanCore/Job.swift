// Analyse (simulation) ou purge d'un dossier, avec le journal : mêmes étapes et mêmes textes que CleanerWorker.run (Python).

import Foundation

public enum Tone: Sendable { case plain, accent, warning, danger, success, muted }

public struct Seg: Equatable, Sendable {
    public var text: String
    public var tone: Tone
    public var bold: Bool
    public init(_ text: String, _ tone: Tone = .plain, bold: Bool = false) { self.text = text; self.tone = tone; self.bold = bold }
}

/// Une ligne du journal : suite de morceaux colorés.
public typealias LogLine = [Seg]

public struct JobResult: Equatable, Sendable {
    public var clean: Bool
    public var files: Int
    public var dirs: Int
    public var errors: Int
    public var summary: String
    public var cancelled = false
    /// Taille réellement libérée par une purge (les éléments en échec ne comptent pas).
    public var freed: Int64 = 0
    /// Éléments de la liste analysée laissés en place parce qu'ils ont changé depuis l'analyse.
    public var skipped = 0
}

/// Avancement du travail pour la barre de progression : `fraction` de 0 à 1 (0 pendant le comptage), compteurs en direct.
public struct JobProgress: Equatable, Sendable {
    public enum Phase: Sendable { case counting, scanning, removing, done }
    public var phase: Phase
    public var fraction: Double
    public var seen = 0, total = 0
    public var files = 0, dirs = 0
    public var bytes: Int64 = 0
    public init(phase: Phase, fraction: Double, seen: Int = 0, total: Int = 0, files: Int = 0, dirs: Int = 0, bytes: Int64 = 0) {
        self.phase = phase; self.fraction = fraction; self.seen = seen; self.total = total
        self.files = files; self.dirs = dirs; self.bytes = bytes
    }
}

/// Chemin relatif au dossier cible (comme os.path.relpath pour les chemins issus du parcours).
func relativePath(_ path: String, to target: String) -> String {
    var base = target
    while base.count > 1 && base.hasSuffix("/") { base.removeLast() }
    let prefix = base == "/" ? "/" : base + "/"
    return path.hasPrefix(prefix) ? String(path.dropFirst(prefix.count)) : path
}

/// Exécute le travail. `isCancelled` est consulté entre deux éléments ; `log` reçoit les lignes, `status` les messages d'état.
public func runJob(target: String, clean: Bool, approved: ScanResult? = nil, isCancelled: () -> Bool = { false },
                   log: (LogLine) -> Void, status: (String) -> Void,
                   progress: (JobProgress) -> Void = { _ in },
                   found onScan: (ScanResult) -> Void = { _ in }) -> JobResult {
    let modeText = clean ? L("PURGE") : L("SIMULATION, aucune modification")
    status(L("Traitement en cours ({mode})…", ["mode": modeText]))
    log([Seg(L("Dossier :"), .accent, bold: true), Seg(" " + target)])
    log([Seg(L("Mode :"), .accent, bold: true), Seg(" " + modeText)])

    // Une purge venant de l'appli reçoit la liste analysée et confirmée : elle ne réanalyse rien et ne supprime qu'elle.
    let found: ScanResult
    if clean, let approved {
        found = approved
    } else {
        // Comptage rapide d'abord : le total permet d'afficher un pourcentage. Sans liste fournie, une purge occupe la 1re
        // moitié de la barre pour l'analyse et la 2e pour la suppression.
        progress(JobProgress(phase: .counting, fraction: 0))
        let entries = countEntries(target, isCancelled: isCancelled, progress: { progress(JobProgress(phase: .counting, fraction: 0, seen: $0)) })
        let scanShare = clean ? 0.5 : 1.0
        found = scan(target, isCancelled: isCancelled, progress: { p in
            let f = entries > 0 ? min(1, Double(p.seen) / Double(entries)) : 1
            progress(JobProgress(phase: .scanning, fraction: f * scanShare, seen: p.seen, total: entries, files: p.files, dirs: p.dirs, bytes: p.bytes))
        })
    }
    onScan(found)
    let removeStart = approved == nil ? 0.5 : 0
    if isCancelled() {
        log([]); log([Seg(L("Interrompu. Aucune modification."), .warning)])
        return JobResult(clean: clean, files: 0, dirs: 0, errors: 0, summary: L("Interrompu. Aucune modification."), cancelled: true)
    }
    if found.walkErrors > 0 { log([Seg(L("{count} dossier(s) illisible(s) ignoré(s).", ["count": found.walkErrors]), .warning)]) }

    if found.files.isEmpty && found.dirs.isEmpty {
        log([])
        log([Seg(L("✓ Aucun résidu détecté. Le dossier est propre."), .success)])
        return JobResult(clean: clean, files: 0, dirs: 0, errors: 0, summary: L("Analyse terminée : aucun résidu."))
    }

    let total = found.files.reduce(0) { $0 + $1.size } + found.dirs.reduce(0) { $0 + $1.size }
    log([])
    log([Seg(L("Détectés : {files} fichier(s), {dirs} dossier(s), {size}",
               ["files": found.files.count, "dirs": found.dirs.count, "size": formatSize(total)]), bold: true)])
    log([])

    let nbsp = "\u{00a0}\u{00a0}"
    var deletedFiles = 0, deletedDirs = 0, errors = 0
    var freed: Int64 = 0
    var skipped = 0
    let items = found.files.count + found.dirs.count
    var handled = 0
    func advance() {
        handled += 1
        guard clean else { return }
        progress(JobProgress(phase: .removing, fraction: removeStart + (1 - removeStart) * Double(handled) / Double(items), seen: handled, total: items,
                             files: deletedFiles, dirs: deletedDirs, bytes: total))
    }

    for item in found.files {
        if isCancelled() { break }
        defer { advance() }
        let rel = relativePath(item.path, to: target)
        if !clean {
            log([Seg(nbsp), Seg(L("[DÉTECTÉ]"), .warning), Seg(" \(rel) (\(formatSize(item.size)))")])
            continue
        }
        do {
            guard try removeListedFile(item, below: target) else {
                skipped += 1
                log([Seg(nbsp), Seg(L("[CONSERVÉ]"), .warning), Seg(" \(rel)")])
                continue
            }
            deletedFiles += 1
            freed += item.size
            log([Seg(nbsp), Seg(L("[SUPPRIMÉ]"), .danger), Seg(" \(rel) (\(formatSize(item.size)))")])
        } catch {
            errors += 1
            log([Seg(nbsp), Seg(L("[ERREUR]"), .danger, bold: true), Seg(" \(rel) : \(error)")])
        }
    }

    for item in found.dirs {
        if isCancelled() { break }
        defer { advance() }
        let rel = relativePath(item.path, to: target)
        if !clean {
            log([Seg(nbsp), Seg(L("[DOSSIER DÉTECTÉ]"), .warning), Seg(" \(rel)/ (\(formatSize(item.size)))")])
            continue
        }
        do {
            let done = try removeListedFolder(item, below: target)  // un lien symbolique est supprimé seul, jamais sa cible
            freed += done.freed
            guard done.removed else {
                skipped += 1
                log([Seg(nbsp), Seg(L("[CONSERVÉ]"), .warning), Seg(" \(rel)/")])
                continue
            }
            deletedDirs += 1
            log([Seg(nbsp), Seg(L("[DOSSIER SUPPRIMÉ]"), .danger), Seg(" \(rel)/")])
        } catch {
            errors += 1
            log([Seg(nbsp), Seg(L("[ERREUR DOSSIER]"), .danger, bold: true), Seg(" \(rel) : \(error)")])
        }
    }

    log([])
    if skipped > 0 {
        log([Seg(L("{count} élément(s) modifié(s) ou disparu(s) depuis l'analyse : rien de nouveau n'a été supprimé. Relancez l'analyse.", ["count": skipped]), .warning)])
    }
    if clean && isCancelled() {
        let summary = L("Purge interrompue : {files} fichier(s) et {dirs} dossier(s) supprimés.", ["files": deletedFiles, "dirs": deletedDirs])
        log([Seg(summary, .warning)])
        return JobResult(clean: true, files: deletedFiles, dirs: deletedDirs, errors: errors, summary: summary, cancelled: true)
    }
    if clean {
        let summary = L("Purge terminée : {files} fichier(s) et {dirs} dossier(s) supprimés.", ["files": deletedFiles, "dirs": deletedDirs])
        log([Seg("✓ \(summary)", .success)])
        if errors > 0 {
            log([Seg(L("Erreur : {count} élément(s) n'ont pas pu être supprimés. Vérifiez qu'ils ne sont pas ouverts ou protégés.", ["count": errors]), .danger)])
        }
        return JobResult(clean: true, files: deletedFiles, dirs: deletedDirs, errors: errors, summary: summary, freed: freed, skipped: skipped)
    }
    let summary = L("Analyse terminée : {files} fichier(s) et {dirs} dossier(s) à purger.", ["files": found.files.count, "dirs": found.dirs.count])
    log([Seg("✓ \(summary)", .accent)])
    log([Seg(L("Rien n'a été supprimé. Cliquez sur « {btn} » pour les supprimer.", ["btn": L("Purger les résidus")]), .muted)])
    return JobResult(clean: false, files: found.files.count, dirs: found.dirs.count, errors: 0, summary: summary)
}
