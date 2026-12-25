// État de l'appli : dossier choisi, journal, état, travail en arrière-plan (analyse ou purge) et arrêt propre.

import AppKit
import CleanCore
import Observation
import SwiftUI

enum StatusTone { case none, success, danger }

/// Drapeau d'arrêt partagé avec le fil de travail.
final class CancelFlag: @unchecked Sendable {
    private let lock = NSLock()
    private var flag = false
    var isSet: Bool { lock.lock(); defer { lock.unlock() }; return flag }
    func set() { lock.lock(); flag = true; lock.unlock() }
}

/// Lignes du journal en attente d'affichage : le fil de travail les dépose, l'interface les prend par paquets.
final class LogStore: @unchecked Sendable {
    private let lock = NSLock()
    private var pending: [LogLine] = []
    private var clearRequested = false

    func add(_ line: LogLine) { lock.lock(); pending.append(line); lock.unlock() }
    func clear() { lock.lock(); pending.removeAll(); clearRequested = true; lock.unlock() }
    func take() -> (clear: Bool, lines: [LogLine]) {
        lock.lock(); defer { lock.unlock() }
        let out = (clearRequested, pending)
        pending.removeAll(); clearRequested = false
        return out
    }
}

/// Dernier avancement déposé par le fil de travail ; l'interface le lit par paquets avec le journal.
final class ProgressStore: @unchecked Sendable {
    private let lock = NSLock()
    private var last: JobProgress?
    func set(_ p: JobProgress) { lock.lock(); last = p; lock.unlock() }
    func take() -> JobProgress? { lock.lock(); defer { lock.unlock() }; return last }
}

@MainActor @Observable
final class AppModel {
    var folder = "" { didSet { folderChanged() } }
    var status = ""
    var statusTone: StatusTone = .none
    var busy = false
    var tick = 0  // change à chaque retraduction (changement de langue)
    var logTick = 0  // change quand le journal a du nouveau

    /// Dossier, fichiers et dossiers de la dernière analyse non vide : la purge n'est proposée qu'après elle.
    var scanned: (folder: String, files: Int, dirs: Int, list: ScanResult)?

    /// Avancement affiché dans le panneau de progression ; nil tant qu'aucun travail n'a été lancé sur ce dossier.
    var progress: JobProgress?
    var progressClean = false
    var duration: Int?

    // Dialogues
    var confirming = false
    var missingFolder = false
    var resultText: String?

    let log = LogStore()
    private let progressStore = ProgressStore()
    private var startedAt = Date()
    private var cancel = CancelFlag()
    private let done = DispatchSemaphore(value: 0)
    private var running = false
    private var closing = false  // fermeture demandée pendant une opération

    init() { status = L("Choisissez un dossier pour commencer.") }

    var trimmed: String { folder.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Dossier saisi s'il existe, sinon chaîne vide.
    var validFolder: String {
        var isDir: ObjCBool = false
        return !trimmed.isEmpty && FileManager.default.fileExists(atPath: trimmed, isDirectory: &isDir) && isDir.boolValue ? trimmed : ""
    }

    var canPurge: Bool { !busy && scanned != nil && scanned!.folder == trimmed }

    private func folderChanged() {
        if let s = scanned, s.folder != trimmed { scanned = nil }
        if !busy { progress = nil }
        if !busy { status = validFolder.isEmpty ? L("Choisissez un dossier pour commencer.") : L("Dossier prêt. Lancez l'analyse.") ; statusTone = .none }
    }

    func chosen(_ url: URL) {
        folder = url.path
        log.clear(); logTick += 1
        log.add([Seg(L("Dossier sélectionné : ")), Seg(url.path, .accent)])
        logTick += 1
        status = L("Dossier prêt. Lancez l'analyse.")
        statusTone = .none
    }

    // MARK: Actions

    func start(clean: Bool) {
        guard !busy else { return }
        // Une purge ne porte que sur la liste analysée et annoncée dans la confirmation
        let approved = clean && canPurge ? scanned?.list : nil
        if clean && approved == nil { return }
        let target = validFolder
        if target.isEmpty { missingFolder = true; return }
        log.clear(); logTick += 1
        busy = true
        statusTone = .none
        progressClean = clean
        duration = nil
        startedAt = Date()
        progress = JobProgress(phase: .counting, fraction: 0)
        let pstore = progressStore
        let flag = CancelFlag()
        cancel = flag
        running = true
        let store = log
        let sem = done
        Thread.detachNewThread { [weak self] in
            var found: ScanResult?
            let result = runJob(target: target, clean: clean, approved: approved, isCancelled: { flag.isSet },
                                log: { store.add($0) }, 
                                status: { s in DispatchQueue.main.async { MainActor.assumeIsolated { self?.status = s } } },
                                progress: { pstore.set($0) },
                                found: { found = $0 })
            let list = found
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.finished(result, list) } }
            sem.signal()
        }
        pump()
    }

    /// Affiche le journal par paquets (toutes les 0,1 s) tant que le travail tourne, sans figer l'interface.
    private func pump() {
        logTick += 1
        if busy, let p = progressStore.take() { progress = p }
        guard busy else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { MainActor.assumeIsolated { self.pump() } }
    }

    private func finished(_ r: JobResult, _ list: ScanResult?) {
        running = false
        if closing { return }  // fenêtre en cours de fermeture : pas de message de fin
        if r.cancelled {
            progress = nil
        } else {
            var p = progressStore.take() ?? JobProgress(phase: .done, fraction: 1)
            p.phase = .done; p.fraction = 1
            if r.clean { p.files = r.files; p.dirs = r.dirs; p.bytes = r.freed }
            progress = p
            duration = max(1, Int(Date().timeIntervalSince(startedAt).rounded()))
        }
        if let list, !r.cancelled, !r.clean, r.files + r.dirs > 0 { scanned = (trimmed, r.files, r.dirs, list) } else { scanned = nil }
        busy = false
        logTick += 1
        if r.cancelled {
            status = r.summary
            statusTone = .none
        } else if r.clean {
            status = r.summary
            statusTone = r.errors > 0 ? .danger : .success
            resultText = r.summary + (r.errors > 0 ? "\n\n" + L("Erreur : {count} élément(s) n'ont pas pu être supprimés. Vérifiez qu'ils ne sont pas ouverts ou protégés.", ["count": r.errors]) : "")
            if r.skipped > 0 {
                resultText? += "\n\n" + L("{count} élément(s) modifié(s) ou disparu(s) depuis l'analyse : rien de nouveau n'a été supprimé. Relancez l'analyse.", ["count": r.skipped])
            }
        } else {
            status = r.summary
            statusTone = r.files + r.dirs == 0 ? .success : .none
        }
    }

    /// Demande l'arrêt du travail en cours ; il s'arrête proprement entre deux éléments.
    func interrupt() {
        guard busy else { return }
        cancel.set()
    }

    func askPurge() {
        guard scanned != nil else { return }
        confirming = true
    }

    var confirmText: String {
        L("Supprimer définitivement {files} fichier(s) et {dirs} dossier(s) détectés ?\n\nLes autres fichiers .TXT des mods ne sont pas touchés. Cette opération est irréversible.",
          ["files": scanned?.files ?? 0, "dirs": scanned?.dirs ?? 0])
    }

    /// Fermeture de la fenêtre : on ne coupe pas une suppression brutalement, on l'arrête proprement et on attend.
    /// Renvoie vrai si une opération tournait. Le message de fin n'est alors plus affiché : l'appli se ferme.
    @discardableResult
    func stopAndWait() -> Bool {
        guard running else { return false }
        closing = true
        cancel.set()
        done.wait()
        running = false  // un second appel (fermeture puis Quitter) ne doit pas attendre une seconde fois
        return true
    }

    // MARK: Langue

    func retranslate() {
        tick += 1
        if !busy { status = validFolder.isEmpty ? L("Choisissez un dossier pour commencer.") : L("Dossier prêt. Lancez l'analyse.") ; statusTone = .none }
    }
}
