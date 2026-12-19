/// Creates cached objects. Repositories depend on this abstraction rather than
/// on a concrete storage mechanism, so tests can swap in an in-memory version
/// (see the `CacheTest` module).
public protocol CacheProvider: Sendable {
    func makeCachedObject<Value: Codable & Sendable>(
        fileName: String,
        defaultValue: Value
    ) -> any CachedObject<Value>

    func makeObservableCachedObject<Value: Codable & Sendable>(
        fileName: String,
        defaultValue: Value
    ) -> any ObservableCachedObject<Value>
}
