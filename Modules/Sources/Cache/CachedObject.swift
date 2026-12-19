/// A single value persisted somewhere.
public protocol CachedObject<Value>: Sendable {
    associatedtype Value: Sendable

    func get() -> Value
    func put(_ value: Value)

    /// Reads, changes and saves the value as one step that nothing else can
    /// interleave with. Use this instead of `get()` followed by `put(_:)`
    /// whenever the new value depends on the old one, so two writers (say a
    /// user edit and a background sync) can't overwrite each other.
    /// Returns the value that was saved.
    @discardableResult
    func update(_ transform: (inout Value) -> Void) -> Value
}

/// A `CachedObject` whose changes can be observed.
///
/// The Swift equivalent of the reference project's `FlowCachedObject`:
/// `AsyncStream` plays the role of Kotlin's `Flow`.
public protocol ObservableCachedObject<Value>: CachedObject {
    /// A stream that immediately emits the current value, then every new
    /// value saved with `put(_:)` or `update(_:)`.
    func observe() -> AsyncStream<Value>
}
