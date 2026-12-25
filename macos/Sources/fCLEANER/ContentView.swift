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
        VStack(spacing: 0) {
            band
            VStack(spacing: Socle.M.space3) {
                pageTitle
                pathPanel
                if model.progress != nil { progressPanel }
                logPanel
                actions
            }
            .padding(Socle.M.space3)
        }
        .ignoresSafeArea(.container, edges: .top)  // le bandeau passe sous la barre de titre transparente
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

    /// Bandeau « Mix 2 » de Socle (52 pt) : boutons de fenêtre natifs à gauche, logo vectoriel et nom centrés, filet en bas.
    static let bandHeight: CGFloat = WindowChrome.barHeight

    private var band: some View {
        HStack(spacing: Socle.M.space1) {
            Image(systemName: "sparkles").font(.system(size: 22 * Socle.scale, weight: .semibold)).foregroundStyle(Socle.C.accentText)
            Text(branded: "fCLEANER").ui(Socle.T.display)
        }
        .foregroundStyle(Socle.C.textStrong)
        .frame(maxWidth: .infinity, minHeight: Self.bandHeight, maxHeight: Self.bandHeight)
        .background(Socle.C.surfaceRaised)
        .background(WindowDragArea())
        .overlay(alignment: .bottom) { Rectangle().fill(Socle.C.border).frame(height: 1) }
    }

    /// Titre de page et description, posés sur le fond (le nom de l'appli n'est pas répété).
    private var pageTitle: some View {
        VStack(alignment: .leading, spacing: Socle.M.space1) {
            Text(L("Nettoyeur d'instance")).ui(Socle.T.heading).foregroundStyle(Socle.C.textStrong)
            JustifiedText(text: L("Purge les résidus d'assemblage d'une instance ou d'une collection (MO2, Vortex, Nexus) : métadonnées, modgroups xEdit, caches système, sauvegardes (.BAK), doublons, documents bureautiques, sources graphiques (.PSD, .XCF, .PDN), lisez-moi et licences."),
                          style: Socle.T.body, color: NSColor(Socle.C.textMuted))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Socle.M.space1)
    }

    private var pathPanel: some View {
        panel {
            HStack(spacing: Socle.M.space2) {
                TextField(L("Choisissez le dossier assemblé ou la collection à nettoyer."), text: $model.folder)
                    .socleField()
                    .disabled(model.busy)
                Button(L("Choisir un dossier")) { pickFolder() }
                    .buttonStyle(LookButtonStyle(.secondary)).fixedSize().disabled(model.busy)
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
            // Pourcentage centré en hauteur sur le bloc de trois lignes (étape, barre, compteurs).
            HStack(alignment: .center, spacing: Socle.M.space3) {
                Text(verbatim: "\(pct) %")
                    .ui(Self.percentStyle).monospacedDigit().foregroundStyle(Socle.C.textStrong)
                    .frame(width: (Look.size(Self.percentStyle) * 3.4).rounded(), alignment: .center)  // largeur fixe : la barre ne bouge pas de 9 % à 100 %
                VStack(alignment: .leading, spacing: Socle.M.space2) {
                    HStack {
                        Text(step).ui(Socle.T.body).foregroundStyle(Socle.C.textMuted)
                        Spacer(minLength: Socle.M.space3)
                        Text(count).ui(Socle.T.body).monospacedDigit().foregroundStyle(Socle.C.textStrong)
                    }
                    ProgressBar(fraction: done ? 1 : p.fraction, complete: done)
                    HStack(spacing: Socle.M.space4) {
                        if p.phase != .counting {
                            Text(L("{files} fichier(s)", ["files": p.files]))
                            Text(L("{dirs} dossier(s)", ["dirs": p.dirs]))
                            Text(L(done && model.progressClean ? "{size} libérés" : "{size} à récupérer", ["size": formatSize(p.bytes)]))
                        }
                        if let d = model.duration { Text(L("Durée : {seconds} s", ["seconds": d])) }
                    }
                    .ui(Socle.T.body).monospacedDigit().foregroundStyle(Socle.C.textMuted)
                    .frame(minHeight: 16, alignment: .leading)
                }
            }
        }
    }

    /// Pourcentage de progression : 36 pt gras.
    private static let percentStyle = Socle.TextStyle(size: 36, weight: .bold, tracking: 0, mono: false)

    private var logPanel: some View {
        panel {
            VStack(alignment: .leading, spacing: Socle.M.space2) {
                Text(L("Journal")).ui(Socle.T.title).foregroundStyle(Socle.C.textStrong)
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
                    .ui(Socle.T.body).foregroundStyle(statusColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Button(L("Règles de filtrage")) { showRules() }
                    .buttonStyle(LookButtonStyle(.tertiary)).fixedSize().disabled(model.busy)
                Button(L("Purger les résidus")) { model.askPurge() }
                    .buttonStyle(LookButtonStyle(.secondary)).fixedSize().disabled(!model.canPurge)
                if model.busy {
                    Button(L("Interrompre")) { model.interrupt() }
                        .buttonStyle(LookButtonStyle(.secondary)).fixedSize()
                } else {
                    Button(L("ANALYSER")) { model.start(clean: false) }
                        .buttonStyle(LookButtonStyle(.primary)).fixedSize()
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

/// Barre de progression Socle : piste `bg-sunken`, remplissage `accent-fill` (vert une fois terminé), 14 pt de haut.
struct ProgressBar: View {
    var fraction: Double
    var complete = false

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 7).fill(Socle.C.bgSunken)
                RoundedRectangle(cornerRadius: 7)
                    .fill(complete ? Socle.C.successBorder : Socle.C.accentFill)
                    .frame(width: g.size.width * max(0, min(1, fraction)))
                    .animation(.linear(duration: 0.2), value: fraction)
            }
        }
        .frame(height: 14)
        .accessibilityElement()
        .accessibilityValue(Text(verbatim: "\(Int(fraction * 100)) %"))
    }
}

/// Texte justifié (SwiftUI ne sait pas justifier) : étiquette AppKit qui se mesure à la largeur proposée.
struct JustifiedText: NSViewRepresentable {
    let text: String
    let style: Socle.TextStyle
    let color: NSColor

    func makeNSView(context: Context) -> NSTextField {
        let f = NSTextField(wrappingLabelWithString: "")
        f.isSelectable = false
        f.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return f
    }

    func updateNSView(_ f: NSTextField, context: Context) {
        let para = NSMutableParagraphStyle()
        para.alignment = .justified
        para.hyphenationFactor = 0
        f.attributedStringValue = NSAttributedString(string: text, attributes: [
            .font: Look.nsFont(style, bold: false),
            .foregroundColor: color, .paragraphStyle: para, .kern: style.tracking * Look.size(style)])
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView f: NSTextField, context: Context) -> CGSize? {
        let w = proposal.width ?? 600
        f.preferredMaxLayoutWidth = w
        let h = f.sizeThatFits(NSSize(width: w, height: .greatestFiniteMagnitude)).height
        return CGSize(width: w, height: ceil(h))
    }
}
