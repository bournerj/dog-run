import Foundation

/// Moves the saved JSON files from one folder to another, such as from the
/// app's own folder into the App Group folder that a widget or extension can
/// also reach.
public enum StorageMigration {
    /// Moves every `.json` file in `source` into `destination`, skipping any
    /// that `destination` already has, so a copy that is newer is never
    /// overwritten and running it twice does nothing. Returns the names it
    /// moved. Does nothing if `source` is `destination`, or can't be read.
    @discardableResult
    public static func moveJSONFiles(
        from source: URL,
        to destination: URL,
        fileManager: FileManager = .default
    ) -> [String] {
        guard source.standardizedFileURL != destination.standardizedFileURL else { return [] }
        guard let names = try? fileManager.contentsOfDirectory(atPath: source.path(percentEncoded: false)) else {
            return []
        }
        try? fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
        var moved: [String] = []
        for name in names where name.hasSuffix(".json") {
            let target = destination.appending(path: name)
            guard !fileManager.fileExists(atPath: target.path(percentEncoded: false)) else { continue }
            do {
                try fileManager.moveItem(at: source.appending(path: name), to: target)
                moved.append(name)
            } catch {
                // Left where it was; the next launch tries again.
                continue
            }
        }
        return moved.sorted()
    }
}
