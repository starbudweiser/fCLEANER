// Fenêtre « Réglages » (Socle) : thème, taille de l'interface, police très lisible, taille du texte, mises à jour.
// Même bandeau centré que la fenêtre principale ; les réglages s'appliquent aussitôt.

import AppKit
import CleanCore
import SwiftUI

/// Choix segmenté Socle : sélection par un fond (jamais un contour), boutons de même taille.
struct SegPick<T: Hashable>: View {
    let items: [(T, String)]
    @Binding var selection: T
    var enabled: (T) -> Bool = { _ in true }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(items.indices, id: \.self) { i in
                let (value, label) = items[i]
                Button { selection = value } label: {
                    Text(label).ui(Socle.T.label).lineLimit(1).fixedSize()
                        .foregroundStyle(selection == value ? Socle.C.textStrong : Socle.C.textMuted)
                        .padding(.horizontal, Socle.M.space2_5)
                        .frame(minHeight: 24)
                        .background(selection == value ? Socle.C.control : .clear, in: RoundedRectangle(cornerRadius: Socle.M.radius))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!enabled(value))
                .opacity(enabled(value) ? 1 : Socle.M.opacityDisabled)
            }
        }
        .padding(2)
        .background(Socle.C.bgSunken, in: RoundedRectangle(cornerRadius: Socle.M.radiusMd))
    }
}

struct SettingsView: View {
    @Bindable var prefs: Prefs
    var zooms: [Double]

    var body: some View {
        let _ = prefs.tick
        VStack(spacing: 0) {
            HStack(spacing: Socle.M.space1) {
                Image(systemName: "sparkles").font(.system(size: 22 * Socle.scale, weight: .semibold)).foregroundStyle(Socle.C.accentText)
                Text(L("Réglages")).ui(Socle.T.display)
            }
            .foregroundStyle(Socle.C.textStrong)
            .frame(maxWidth: .infinity, minHeight: WindowChrome.barHeight, maxHeight: WindowChrome.barHeight)
            .background(Socle.C.surfaceRaised)
            .background(WindowDragArea())
            .overlay(alignment: .bottom) { Rectangle().fill(Socle.C.border).frame(height: 1) }

            VStack(spacing: Socle.M.space3) {
                card(L("Apparence")) {
                    row(L("Thème"), L("Sombre par défaut. Auto suit le réglage du Mac.")) {
                        SegPick(items: [("light", L("Clair")), ("dark", L("Sombre")), ("auto", L("Auto"))], selection: $prefs.theme)
                    }
                    Divider().overlay(Socle.C.borderSubtle)
                    row(L("Taille de l'interface"), L("Toute la fenêtre grandit d'un bloc. ⌥ +, ⌥ −, ⌥ 0 au clavier.")) {
                        SegPick(items: InterfaceZoom.levels.map { ($0, InterfaceZoom.label($0)) }, selection: $prefs.zoom,
                                enabled: { zooms.contains($0) })
                    }
                }
                card(L("Typographie")) {
                    row(L("Police très lisible"), L("Atkinson Hyperlegible Next à la place de la police du système.")) {
                        Toggle("", isOn: $prefs.legible).labelsHidden().toggleStyle(.switch).tint(Socle.C.accentFill)
                    }
                    Divider().overlay(Socle.C.borderSubtle)
                    row(L("Taille du texte"), L("Agrandit seulement les textes, en plus de la taille de l'interface.")) {
                        SegPick(items: Look.textSizes.map { ($0, InterfaceZoom.label($0)) }, selection: $prefs.textSize)
                    }
                }
                card(L("Mises à jour")) {
                    row(L("Installer les mises à jour automatiquement"), L("Recherche une fois par jour, jamais pendant un traitement.")) {
                        Toggle("", isOn: $prefs.autoUpdate).labelsHidden().toggleStyle(.switch).tint(Socle.C.accentFill)
                    }
                }
            }
            .padding(Socle.M.space3)
        }
        .ignoresSafeArea(.container, edges: .top)
        .frame(width: 620)
        .background(Socle.C.bg)
    }

    private func card<C: View>(_ title: String, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: Socle.M.space1) {
            Text(title).ui(Socle.T.title).foregroundStyle(Socle.C.textStrong)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Socle.M.space3)
        .background(Socle.C.surface, in: RoundedRectangle(cornerRadius: Socle.M.radiusMd))
    }

    private func row<C: View>(_ label: String, _ hint: String, @ViewBuilder _ control: () -> C) -> some View {
        HStack(spacing: Socle.M.space3) {
            VStack(alignment: .leading, spacing: 0) {
                Text(label).ui(Socle.T.body).foregroundStyle(Socle.C.textStrong)
                Text(hint).ui(Socle.T.meta).foregroundStyle(Socle.C.textMuted).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            control().fixedSize()
        }
        .padding(.vertical, Socle.M.space2_5)
    }
}

@MainActor
enum SettingsWindow {
    private static var window: NSWindow?

    static func show(prefs: Prefs, zooms: [Double]) {
        if let w = window, w.isVisible { w.makeKeyAndOrderFront(nil); return }
        let host = NSHostingView(rootView: SettingsView(prefs: prefs, zooms: zooms))
        host.setFrameSize(host.fittingSize)
        let w = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                         styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        w.title = L("Réglages")
        w.titlebarAppearsTransparent = true
        w.titleVisibility = .hidden
        w.isReleasedWhenClosed = false
        w.contentView = host
        w.backgroundColor = NSColor(Socle.C.bg)
        w.socleCenter()
        window = w
        placeButtons(w)
        w.present()
        DispatchQueue.main.async { placeButtons(w) }
    }

    /// Boutons de fenêtre centrés dans le bandeau de 52 pt (cette fenêtre ne suit pas la taille de l'interface).
    static func placeButtons(_ w: NSWindow) {
        guard let close = w.standardWindowButton(.closeButton), let bar = close.superview?.superview else { return }
        let h = WindowChrome.barHeight
        bar.frame = NSRect(x: 0, y: w.frame.height - h, width: w.frame.width, height: h)
        close.superview?.frame = bar.bounds
        for (i, kind) in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton].enumerated() {
            guard let b = w.standardWindowButton(kind) else { continue }
            b.setFrameOrigin(NSPoint(x: 20 + CGFloat(i) * 23, y: (h - b.frame.height) / 2))
        }
    }
}
