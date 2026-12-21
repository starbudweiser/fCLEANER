// Réglages de l'appli : thème, taille de l'interface, police très lisible, taille du texte, mises à jour.
// Mémorisés dans config.json ; chaque changement s'applique aussitôt.

import AppKit
import CleanCore
import Observation
import SwiftUI

@MainActor @Observable
final class Prefs {
    var theme: String { didSet { if theme != oldValue { save(); applyTheme() } } }
    var zoom: Double { didSet { if zoom != oldValue { save(); onZoom?(zoom) } } }
    var textSize: Double { didSet { if textSize != oldValue { save(); applyLook() } } }
    var legible: Bool { didSet { if legible != oldValue { save(); applyLook() } } }
    var autoUpdate: Bool { didSet { if autoUpdate != oldValue { save() } } }
    /// Change à chaque réglage visuel : les vues relisent leurs polices.
    var tick = 0

    @ObservationIgnored var onZoom: ((Double) -> Void)?
    @ObservationIgnored var onLook: (() -> Void)?
    @ObservationIgnored private var loading = true

    init(_ config: [String: Any] = Config.load()) {
        theme = Config.theme(config)
        zoom = Config.zoom(config)
        textSize = Config.textSize(config)
        legible = Config.legible(config)
        autoUpdate = Config.autoUpdate(config)
        Look.apply(legible: legible, textScale: textSize)
        loading = false
    }

    private func save() {
        guard !loading else { return }
        var c = Config.load()
        c["theme"] = theme; c["zoom"] = zoom; c["textSize"] = textSize; c["legibleFont"] = legible; c["autoUpdate"] = autoUpdate
        Config.save(c)
    }

    func applyTheme() {
        Socle.apply(theme == "light" ? .light : theme == "auto" ? .system : .dark)
        tick += 1
        onLook?()
    }

    func applyLook() {
        Look.apply(legible: legible, textScale: textSize)
        tick += 1
        onLook?()
    }
}
