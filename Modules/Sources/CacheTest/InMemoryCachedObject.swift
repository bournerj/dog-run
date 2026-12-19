import Cache
import Synchronization

/// A `CachedObject` that only lives in memory. For tests.
public final class InMemoryCachedObject<Value: Sendable>: CachedObject {
    private let value: Mutex<Value>

    public init(_ value: Value) {
        self.value = Mutex(value)
    }

    public func get() -> Value {
        value.withLock { $0 }
    }

    public func put(_ newValue: Value) {
        value.withLock { $0 = newValue }
    }

    @discardableResult
    public func update(_ transform: (inout Value) -> Void) -> Value {
        value.withLock { value in
            transform(&value)
            return value
        }
    }
}
