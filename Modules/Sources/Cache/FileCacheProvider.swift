import Foundation

/// Production `CacheProvider`: stores each cached object as a JSON file in a
/// directory. The app chooses which one (see CompositionRoot).
public struct FileCacheProvider: CacheProvider {
    private let directory: URL

    public init(directory: URL) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    public func makeCachedObject<Value: Codable & Sendable>(
        fileName: String,
        defaultValue: Value
    ) -> any CachedObject<Value> {
        FileCachedObject(fileURL: fileURL(for: fileName), defaultValue: defaultValue)
    }

    public func makeObservableCachedObject<Value: Codable & Sendable>(
        fileName: String,
        defaultValue: Value
    ) -> any ObservableCachedObject<Value> {
        RealObservableCachedObject(
            cachedObject: makeCachedObject(fileName: fileName, defaultValue: defaultValue)
        )
    }

    private func fileURL(for fileName: String) -> URL {
        directory.appending(path: "\(fileName).json")
    }
}
