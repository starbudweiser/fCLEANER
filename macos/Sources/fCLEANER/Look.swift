// Apparence réglable (Socle) : police très lisible et taille du texte. Les tailles de Socle × 1,1 restent la base ;
// la taille du texte s'y ajoute, la taille de l'interface (InterfaceZoom) agrandit toute la fenêtre.

import AppKit
import CoreText
import SwiftUI

enum Look {
    static let family = "Atkinson Hyperlegible Next"
    static let textSizes: [Double] = [1, 1.15, 1.3, 1.5]
    nonisolated(unsafe) static var legible = false
    nonisolated(unsafe) static var textScale: CGFloat = 1

    private static let registered: Bool = {
        let url = Bundle.main.url(forResource: "AtkinsonHyperlegibleNext", withExtension: "ttf", subdirectory: "fonts")
            ?? URL(fileURLWithPath: "assets/fonts/AtkinsonHyperlegibleNext.ttf")  // essais hors du paquet
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        return NSFontManager.shared.availableMembers(ofFontFamily: family)?.isEmpty == false
    }()

    static func apply(legible on: Bool, textScale scale: Double) {
        legible = on && registered
        textScale = CGFloat(scale)
    }

    /// Taille affichée d'un style Socle, taille du texte comprise.
    static func size(_ s: Socle.TextStyle) -> CGFloat { max(8, (s.size * Socle.scale * textScale).rounded()) }

    /// Police AppKit d'un style (journal, texte justifié).
    static func nsFont(_ s: Socle.TextStyle, bold: Bool? = nil) -> NSFont {
        let isBold = bold ?? (s.weight == .bold || s.weight == .semibold)
        let w: NSFont.Weight = isBold ? .bold : (s.weight == .medium ? .medium : .regular)
        if s.mono { return .monospacedSystemFont(ofSize: size(s), weight: w) }
        if legible, let f = NSFont(name: family, size: size(s)) {
            return isBold ? (NSFontManager.shared.convert(f, toHaveTrait: .boldFontMask)) : f
        }
        return .systemFont(ofSize: size(s), weight: w)
    }
}

extension Font {
    static func ui(_ s: Socle.TextStyle) -> Font {
        if s.mono { return .system(size: Look.size(s), weight: s.weight, design: .monospaced) }
        if Look.legible { return .custom(Look.family, fixedSize: Look.size(s)).weight(s.weight) }
        return .system(size: Look.size(s), weight: s.weight)
    }
}

extension View {
    /// Comme `.socle(style)`, mais suit la police très lisible et la taille du texte.
    func ui(_ s: Socle.TextStyle) -> some View { font(.ui(s)).tracking(s.tracking * Look.size(s)) }
}

/// Boutons Socle (primaire, secondaire, tertiaire) dont le texte suit la taille du texte et la police choisies.
struct LookButtonStyle: ButtonStyle {
    typealias Variant = SocleButtonStyle.Variant
    let variant: Variant
    init(_ variant: Variant) { self.variant = variant }

    func makeBody(configuration: Configuration) -> some View { Styled(configuration: configuration, variant: variant) }

    private struct Styled: View {
        let configuration: Configuration
        let variant: Variant
        @Environment(\.isEnabled) private var enabled
        @State private var hover = false

        var body: some View {
            configuration.label
                .lineLimit(1).multilineTextAlignment(.center)
                .ui(variant == .primary ? Socle.T.buttonFlow : Socle.T.button)
                .foregroundStyle(variant == .primary ? Socle.C.onAccentFill : Socle.C.textStrong)
                .padding(.horizontal, Socle.M.space4)
                .frame(minHeight: Socle.M.sizeControlLg)
                .background(background, in: RoundedRectangle(cornerRadius: Socle.M.radius))
                .contentShape(Rectangle())
                .opacity(enabled ? 1 : Socle.M.opacityDisabled)
                .onHover { hover = $0 }
                .animation(.easeOut(duration: 0.15), value: hover)
        }

        private var background: Color {
            let pressed = configuration.isPressed && enabled
            let hovered = hover && enabled
            switch variant {
            case .primary, .action: return pressed ? Socle.C.accentFillPressed : hovered ? Socle.C.accentFillHover : Socle.C.accentFill
            case .secondary: return pressed ? Socle.C.controlPressed : hovered ? Socle.C.controlHover : Socle.C.control
            case .tertiary: return pressed ? Socle.C.controlPressed : hovered ? Socle.C.controlStrong : .clear
            }
        }
    }
}
