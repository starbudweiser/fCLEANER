// Parcours de dossier équivalent à os.walk (descendant, liens symboliques jamais suivis) et tailles.

import Foundation

/// Identité d'une entrée au moment de l'analyse : la purge ne supprime que ce qui est resté le même.
public struct Stamp: Equatable, Sendable {
    let device: Int32, inode: UInt64, mode: mode_t, size: Int64, seconds: Int, nanoseconds: Int

    init?(_ path: String) {
        var st = stat()
        guard lstat(path, &st) == 0 else { return nil }
        device = st.st_dev; inode = st.st_ino; mode = st.st_mode & S_IFMT; size = Int64(st.st_size)
        seconds = st.st_mtimespec.tv_sec; nanoseconds = st.st_mtimespec.tv_nsec
    }

    var isDirectory: Bool { mode == S_IFDIR }
    var isLink: Bool { mode == S_IFLNK }
    /// Même entrée, contenu mis à part (la date d'un dossier change dès qu'on y ajoute quelque chose).
    func sameEntry(_ other: Stamp) -> Bool { device == other.device && inode == other.inode && mode == other.mode }
}

/// Élément contenu dans un dossier retenu ; `size` vaut 0 pour ce qui ne compte pas dans la taille du dossier.
public struct Entry: Equatable, Sendable {
    let path: String
    let size: Int64
    let stamp: Stamp?
}

public struct Item: Equatable, Sendable {
    public let path: String
    public let size: Int64
    let stamp: Stamp?
    /// Contenu d'un dossier retenu, tel qu'analysé.
    let contents: [Entry]
    /// Faux si une partie du dossier était illisible.
    let complete: Bool

    init(path: String, size: Int64, stamp: Stamp?, contents: [Entry] = [], complete: Bool = true) {
        self.path = path; self.size = size; self.stamp = stamp; self.contents = contents; self.complete = complete
    }
}

public struct ScanResult: Sendable {
    public var files: [Item] = []
    public var dirs: [Item] = []
    public var walkErrors = 0
}

func joinPath(_ root: String, _ name: String) -> String {
    root.hasSuffix("/") ? root + name : root + "/" + name
}

func isSymlink(_ path: String) -> Bool {
    var st = stat()
    return lstat(path, &st) == 0 && (st.st_mode & S_IFMT) == S_IFLNK
}

/// Contenu d'un dossier : noms des sous-dossiers (liens vers un dossier compris, comme scandir().is_dir()) et des autres entrées.
/// Renvoie nil si le dossier est illisible.
func listDir(_ path: String) -> (dirs: [String], files: [String])? {
    guard let d = opendir(path) else { return nil }
    defer { closedir(d) }
    var dirs: [String] = [], files: [String] = []
    while let e = readdir(d) {
        let name = withUnsafePointer(to: &e.pointee.d_name) {
            $0.withMemoryRebound(to: CChar.self, capacity: Int(MAXNAMLEN) + 1) { String(cString: $0) }
        }
        if name == "." || name == ".." { continue }
        var isDir = false
        switch Int32(e.pointee.d_type) {
        case Int32(DT_DIR): isDir = true
        case Int32(DT_LNK), Int32(DT_UNKNOWN):
            var st = stat()
            isDir = stat(joinPath(path, name), &st) == 0 && (st.st_mode & S_IFMT) == S_IFDIR
        default: break
        }
        if isDir { dirs.append(name) } else { files.append(name) }
    }
    return (dirs, files)
}

/// Parcours descendant. `visit(root, &dirs, files)` peut retirer des sous-dossiers de `dirs` pour ne pas les explorer ;
/// renvoie false pour arrêter. Les liens symboliques vers un dossier sont listés mais pas explorés.
/// Renvoie le nombre de dossiers illisibles rencontrés.
@discardableResult
func walk(_ top: String, _ visit: (_ root: String, _ dirs: inout [String], _ files: [String]) -> Bool) -> Int {
    var errors = 0
    func go(_ root: String) -> Bool {
        guard let (dirs0, files) = listDir(root) else { errors += 1; return true }
        var dirs = dirs0
        if !visit(root, &dirs, files) { return false }
        for d in dirs {
            let p = joinPath(root, d)
            if !isSymlink(p), !go(p) { return false }
        }
        return true
    }
    _ = go(top)
    return errors
}

/// Dossier retenu : son contenu et la taille cumulée de ses fichiers. Un lien symbolique n'a ni l'un ni l'autre.
func folderItem(_ path: String) -> Item {
    let stamp = Stamp(path)
    if isSymlink(path) { return Item(path: path, size: 0, stamp: stamp) }
    var total: Int64 = 0
    var contents: [Entry] = []
    let errors = walk(path) { root, dirs, files in
        for d in dirs {
            let p = joinPath(root, d)
            contents.append(Entry(path: p, size: 0, stamp: Stamp(p)))
        }
        for f in files {
            let p = joinPath(root, f)
            let s = Stamp(p)
            total += s?.size ?? 0
            contents.append(Entry(path: p, size: s?.size ?? 0, stamp: s))
        }
        return true
    }
    return Item(path: path, size: total, stamp: stamp, contents: contents, complete: errors == 0)
}

/// Dossier où un mod pose ses métadonnées : le dossier analysé, `Data`, un sous-dossier direct (hors dossiers de ressources
/// du jeu) ou un mod rangé dans un dossier `mods`.
func isModRoot(_ folder: String, in target: String) -> Bool {
    if folder == target { return true }
    let parts = relativePath(folder, to: target).split(separator: "/").map { $0.lowercased() }
    guard let name = parts.last else { return true }
    if name == "data" { return true }
    if parts.count == 1 { return !Patterns.assetDirs.contains(name) }
    return parts[parts.count - 2] == "mods"
}

/// Parcours descendant : un dossier parasite est retenu en bloc et n'est pas exploré,
/// ses fichiers ne sont donc ni comptés ni supprimés deux fois.
/// Nombre d'entrées (fichiers et dossiers) que `scan` va examiner, pour calculer le pourcentage d'avancement.
/// `progress` reçoit le décompte courant ; un dossier parasite compte pour une entrée (son contenu n'est pas exploré).
public func countEntries(_ target: String, isCancelled: () -> Bool = { false }, progress: (Int) -> Void = { _ in }) -> Int {
    var total = 0
    walk(target) { _, dirs, files in
        if isCancelled() { return false }
        total += dirs.count + files.count
        progress(total)
        dirs = dirs.filter { !Patterns.matchesDir($0) }
        return true
    }
    return total
}

/// Avancement de l'analyse : entrées examinées, fichiers et dossiers retenus, taille cumulée.
public struct ScanProgress: Sendable {
    public var seen = 0, files = 0, dirs = 0
    public var bytes: Int64 = 0
}

public func scan(_ target: String, isCancelled: () -> Bool = { false }, progress: (ScanProgress) -> Void = { _ in }) -> ScanResult {
    var result = ScanResult()
    var p = ScanProgress()
    result.walkErrors = walk(target) { root, dirs, files in
        if isCancelled() { return false }
        p.seen += dirs.count + files.count
        var kept: [String] = []
        for d in dirs {
            if Patterns.matchesDir(d) {
                let path = joinPath(root, d)
                let item = folderItem(path)
                result.dirs.append(item)
                p.dirs += 1; p.bytes += item.size
            } else {
                kept.append(d)
            }
        }
        dirs = kept
        for f in files where Patterns.matchesFile(f) && (!Patterns.matchesModRootOnly(f) || isModRoot(root, in: target)) {
            let path = joinPath(root, f)
            let stamp = Stamp(path)
            let size = stamp?.size ?? 0
            result.files.append(Item(path: path, size: size, stamp: stamp))
            p.files += 1; p.bytes += size
        }
        progress(p)
        return true
    }
    return result
}
