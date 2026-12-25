// Tailles lisibles : unités de 1024, séparateur décimal de la langue.

import Foundation

public func formatSize(_ bytes: Int64) -> String {
    let b = Double(bytes)
    if bytes < 1024 { return "\(bytes) \(L("octets"))" }
    func text(_ format: String, _ value: Double, _ unit: String) -> String {
        String(format: format, value).replacingOccurrences(of: ".", with: I18n.decimal[I18n.lang]!) + " " + L(unit)
    }
    if bytes < 1024 * 1024 { return text("%.1f", b / 1024, "Ko") }
    if bytes < 1024 * 1024 * 1024 { return text("%.2f", b / (1024 * 1024), "Mo") }
    return text("%.2f", b / (1024 * 1024 * 1024), "Go")
}
