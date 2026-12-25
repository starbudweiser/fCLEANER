// Suppression définitive (pas la Corbeille), limitée à ce que l'analyse a relevé. Les liens symboliques
// sont supprimés eux-mêmes, jamais leur cible. Erreurs au format de la version Python : « [Errno 13] … : 'chemin' ».

import Foundation

public struct PurgeError: Error, CustomStringConvertible, Equatable {
    public let code: Int32
    public let path: String
    public var description: String { "[Errno \(code)] \(String(cString: strerror(code))): '\(path)'" }
}

/// Supprime un fichier (ou un lien symbolique, lien seul).
public func removeFile(_ path: String) throws {
    if unlink(path) != 0 { throw PurgeError(code: errno, path: path) }
}

/// Vrai si tous les dossiers entre la cible et l'élément sont encore de vrais dossiers : un parent remplacé par un lien
/// depuis l'analyse ferait supprimer ailleurs.
func parentsAreReal(_ path: String, below target: String) -> Bool {
    var current = target
    for part in relativePath(path, to: target).split(separator: "/").dropLast() {
        current = joinPath(current, String(part))
        if Stamp(current)?.isDirectory != true { return false }
    }
    return true
}

/// Supprime un fichier de la liste analysée. Renvoie faux, sans rien toucher, s'il a disparu ou changé.
func removeListedFile(_ item: Item, below target: String) throws -> Bool {
    guard parentsAreReal(item.path, below: target), let now = Stamp(item.path), now == item.stamp else { return false }
    try removeFile(item.path)
    return true
}

/// Supprime, dans un dossier de la liste analysée, ce qui y était à l'analyse, puis le dossier s'il est vide.
/// `removed` est faux quand le dossier est conservé parce qu'il contient du nouveau ou du modifié.
func removeListedFolder(_ item: Item, below target: String) throws -> (removed: Bool, freed: Int64) {
    guard parentsAreReal(item.path, below: target), let now = Stamp(item.path), let then = item.stamp, now.sameEntry(then)
    else { return (false, 0) }
    if now.isLink {  // lien symbolique : le lien seul, jamais sa cible
        try removeFile(item.path)
        return (true, 0)
    }
    var freed: Int64 = 0
    // les plus profonds d'abord : un dossier est vidé avant d'être retiré
    let depth = { (e: Entry) in e.path.utf8.reduce(0) { $1 == UInt8(ascii: "/") ? $0 + 1 : $0 } }
    for entry in item.contents.map({ (depth($0), $0) }).sorted(by: { $0.0 > $1.0 }).map(\.1) {
        guard parentsAreReal(entry.path, below: target), let now = Stamp(entry.path), let then = entry.stamp else { continue }
        if now.isDirectory {
            if now.sameEntry(then), rmdir(entry.path) != 0, errno != ENOTEMPTY { throw PurgeError(code: errno, path: entry.path) }
        } else if now == then {
            try removeFile(entry.path)
            freed += entry.size
        }
    }
    if rmdir(item.path) == 0 { return (true, freed) }
    if errno != ENOTEMPTY || !item.complete { throw PurgeError(code: errno, path: item.path) }
    return (false, freed)
}
