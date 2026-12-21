// Interface : en-tête, dossier, journal, état et boutons (Règles, Purger, Analyser). Mêmes textes et disposition que la version Python
// (Socle : textes × 1,1).

import AppKit
import CleanCore
import SwiftUI

let WINDOW_SIZE = CGSize(width: 920, height: 760)

struct ContentView: View {
    @Bindable var model: AppModel
    var showRules: () -> Void

    var body: some View {
        let _ = model.tick
        VStack(spacing: Socle.M.space3) {
            header
            pathPanel
            if model.progress != nil { progressPanel }
            logPanel
            actions
        }
        .padding(Socle.M.space3)
        .frame(minWidth: 760, minHeight: 640)
        .background(Socle.C.bg)
        .alert("fCLEANER", isPresented: $model.missingFolder) {
            Button(L("OK")) {}
        } message: {
            Text(L("Ce dossier n'existe pas ou n'est plus accessible. Choisissez-en un autre avec « {btn} ».", ["btn": L("Choisir un dossier")]))
        }
        .alert(L("Purger les résidus"), isPresented: $model.confirming) {
            Button(L("Annuler"), role: .cancel) {}  // bouton par défaut : Annuler
            Button(L("Supprimer"), role: .destructive) { model.start(clean: true) }
        } message: { Text(model.confirmText) }
        .alert(L("Purge terminée"), isPresented: Binding(get: { model.resultText != nil }, set: { if !$0 { model.resultText = nil } })) {
            Button(L("OK")) { model.resultText = nil }
        } message: { Text(model.resultText ?? "") }
    }

    private func panel<V: View>(_ raised: Bool = false, @ViewBuilder _ content: () -> V) -> some View {
        content()
            .padding(Socle.M.space3)
            .background(raised ? Socle.C.surfaceRaised : Socle.C.surface, in: RoundedRectangle(cornerRadius: Socle.M.radiusMd))
    }

    /// Nom de l'appli en grand dans l'en-tête (28 pt, gras).
    private static let logoStyle = Socle.TextStyle(size: 28, weight: .bold, tracking: 0.025, mono: false)

    private var header: some View {
        panel(true) {
            VStack(alignment: .leading, spacing: Socle.M.space2) {
                HStack(spacing: Socle.M.space2) {
                    Image(systemName: "sparkles").font(.system(size: 28 * Socle.scale, weight: .semibold)).foregroundStyle(Socle.C.accentText)
                    Text(branded: "fCLEANER")
                }
                .socle(Self.logoStyle).foregroundStyle(Socle.C.textStrong)
                Text(L("Purge les résidus d'assemblage d'une instance ou d'une collection (MO2, Vortex, Nexus) : métadonnées, modgroups xEdit, caches système, sauvegardes (.BAK), doublons, documents bureautiques, sources graphiques (.PSD, .XCF, .PDN), lisez-moi et licences."))
                    .socle(Socle.T.body).foregroundStyle(Socle.C.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var pathPanel: some View {
        panel {
            HStack(spacing: Socle.M.space2) {
                TextField(L("Choisissez le dossier assemblé ou la collection à nettoyer."), text: $model.folder)
                    .socleField()
                    .disabled(model.busy)
                Button(L("Choisir un dossier")) { pickFolder() }
                    .buttonStyle(SocleButtonStyle(.secondary)).fixedSize().disabled(model.busy)
            }
        }
    }

    private var progressPanel: some View {
        let p = model.progress ?? JobProgress(phase: .counting, fraction: 0)
        let done = p.phase == .done
        let pct = done ? 100 : min(99, Int(p.fraction * 100))
        let step: String
        let count: String
        switch p.phase {
        case .counting: step = L("Comptage des éléments…"); count = L("{seen} éléments comptés", ["seen": p.seen.formatted()])
        case .scanning: step = L("Analyse du dossier…"); count = L("{done} / {total} éléments", ["done": p.seen.formatted(), "total": p.total.formatted()])
        case .removing: step = L("Suppression en cours…"); count = L("{done} / {total} éléments", ["done": p.seen.formatted(), "total": p.total.formatted()])
        case .done: step = model.progressClean ? L("Purge terminée") : L("Analyse terminée"); count = ""
        }
        return panel(true) {
            VStack(alignment: .leading, spacing: Socle.M.space2_5) {
                HStack(spacing: Socle.M.space3) {
                    Text(verbatim: "\(pct) %")
                        .socle(Socle.T.stat).monospacedDigit().foregroundStyle(Socle.C.textStrong)
                        .frame(minWidth: 56, alignment: .leading)
                    VStack(spacing: Socle.M.space1_5) {
                        HStack {
                            Text(step).socle(Socle.T.body).foregroundStyle(Socle.C.textMuted)
                            Spacer(minLength: Socle.M.space3)
                            Text(count).socle(Socle.T.body).monospacedDigit().foregroundStyle(Socle.C.textStrong)
                        }
                        ProgressBar(fraction: done ? 1 : p.fraction, complete: done)
                    }
                }
                HStack(spacing: Socle.M.space4) {
                    if p.phase != .counting {
                        Text(L("{files} fichier(s)", ["files": p.files]))
                        Text(L("{dirs} dossier(s)", ["dirs": p.dirs]))
                        Text(L("{size} à récupérer", ["size": formatSize(p.bytes)]))
                    }
                    if let d = model.duration { Text(L("Durée : {seconds} s", ["seconds": d])) }
                }
                .socle(Socle.T.body).monospacedDigit().foregroundStyle(Socle.C.textMuted)
                .frame(height: 16, alignment: .leading)
            }
        }
    }

    private var logPanel: some View {
        panel {
            VStack(alignment: .leading, spacing: Socle.M.space2) {
                Text(L("Journal")).socle(Socle.T.title).foregroundStyle(Socle.C.textStrong)
                LogView(model: model)
                    .overlay(Rectangle().stroke(Socle.C.border, lineWidth: 1))
            }
        }
        .frame(minHeight: 260, maxHeight: .infinity)
    }

    private var actions: some View {
        panel {
            HStack(spacing: Socle.M.space2) {
                Text(model.status)
                    .socle(Socle.T.body).foregroundStyle(statusColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Button(L("Règles de filtrage")) { showRules() }
                    .buttonStyle(SocleButtonStyle(.tertiary)).fixedSize().disabled(model.busy)
                Button(L("Purger les résidus")) { model.askPurge() }
                    .buttonStyle(SocleButtonStyle(.secondary)).fixedSize().disabled(!model.canPurge)
                if model.busy {
                    Button(L("Interrompre")) { model.interrupt() }
                        .buttonStyle(SocleButtonStyle(.secondary)).fixedSize()
                } else {
                    Button(L("ANALYSER")) { model.start(clean: false) }
                        .buttonStyle(SocleButtonStyle(.primary)).fixedSize()
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
    }

    private var statusColor: Color {
        switch model.statusTone {
        case .none: Socle.C.textMuted
        case .success: Socle.C.success
        case .danger: Socle.C.danger
        }
    }

    private func pickFolder() {
        let panel = NSOpenPanel()
        panel.title = L("Choisir le dossier à nettoyer")
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        if !model.trimmed.isEmpty { panel.directoryURL = URL(fileURLWithPath: model.trimmed) }
        if panel.runModal() == .OK, let url = panel.url { model.chosen(url) }
    }
}

/// Barre de progression Socle : piste `bg-sunken`, remplissage `accent-fill` (vert une fois terminé), 8 pt de haut.
struct ProgressBar: View {
    var fraction: Double
    var complete = false

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(Socle.C.bgSunken)
                RoundedRectangle(cornerRadius: 4)
                    .fill(complete ? Socle.C.successBorder : Socle.C.accentFill)
                    .frame(width: g.size.width * max(0, min(1, fraction)))
                    .animation(.linear(duration: 0.2), value: fraction)
            }
        }
        .frame(height: 8)
        .accessibilityElement()
        .accessibilityValue(Text(verbatim: "\(Int(fraction * 100)) %"))
    }
}
