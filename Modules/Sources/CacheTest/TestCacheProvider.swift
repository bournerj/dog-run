import Cache

/// A `CacheProvider` backed by memory, so tests never touch the disk.
public struct TestCacheProvider: CacheProvider {
    public init() {}

    public func makeCachedObject<Value: Codable & Sendable>(
        fileName: String,
        defaultValue: Value
    ) -> any CachedObject<Value> {
        InMemoryCachedObject(defaultValue)
    }

    public func makeObservableCachedObject<Value: Codable & Sendable>(
        fileName: String,
        defaultValue: Value
    ) -> any ObservableCachedObject<Value> {
        RealObservableCachedObject(cachedObject: InMemoryCachedObject(defaultValue))
    }
}
