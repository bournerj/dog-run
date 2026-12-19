import Foundation
import Synchronization

/// Persists a value as a JSON file on disk.
public final class FileCachedObject<Value: Codable & Sendable>: CachedObject {
    private let fileURL: URL
    private let defaultValue: Value
    /// In-memory copy, so reads don't hit the disk every time, with the time
    /// the file was last changed when it was read or written. When the file's
    /// time is different, another process (the app, a widget, an intent) has
    /// saved since, so the copy is out of date and is read again.
    private struct Copy {
        var value: Value
        var fileModified: Date?
    }
    private let cached: Mutex<Copy?> = Mutex(nil)

    public init(fileURL: URL, defaultValue: Value) {
        self.fileURL = fileURL
        self.defaultValue = defaultValue
    }

    public func get() -> Value {
        cached.withLock { cached in
            current(&cached).value
        }
    }

    public func put(_ value: Value) {
        cached.withLock { cached in
            writeToDisk(value)
            cached = Copy(value: value, fileModified: fileModified())
        }
    }

    @discardableResult
    public func update(_ transform: (inout Value) -> Void) -> Value {
        cached.withLock { cached in
            var value = current(&cached).value
            transform(&value)
            writeToDisk(value)
            cached = Copy(value: value, fileModified: fileModified())
            return value
        }
    }

    /// The copy in memory, read again first if the file has changed since.
    private func current(_ cached: inout Copy?) -> Copy {
        let modified = fileModified()
        if let copy = cached, copy.fileModified == modified { return copy }
        let copy = Copy(value: readFromDisk(), fileModified: modified)
        cached = copy
        return copy
    }

    private func fileModified() -> Date? {
        let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path(percentEncoded: false))
        return attributes?[.modificationDate] as? Date
    }

    private func readFromDisk() -> Value {
        (try? Data(contentsOf: fileURL))
            .flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
            ?? defaultValue
    }

    private func writeToDisk(_ value: Value) {
        do {
            let data = try JSONEncoder().encode(value)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // A cache write failing shouldn't crash the app; the in-memory
            // value is still up to date for this session.
            assertionFailure("Failed to write cache at \(fileURL): \(error)")
        }
    }
}
