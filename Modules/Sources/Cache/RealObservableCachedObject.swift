import Foundation
import Synchronization

/// Wraps a `CachedObject` and broadcasts every change to all observers.
///
/// Mirrors `RealFlowCachedObject` in the reference project. Thread safety comes
/// from a `Mutex` (Swift's Synchronization module). Saving and broadcasting
/// happen under the same lock, so observers always see changes in the order
/// they were saved and the last value they receive is the latest one.
public final class RealObservableCachedObject<Value: Sendable>: ObservableCachedObject {
    private let cachedObject: any CachedObject<Value>
    private let continuations = Mutex<[UUID: AsyncStream<Value>.Continuation]>([:])

    public init(cachedObject: any CachedObject<Value>) {
        self.cachedObject = cachedObject
    }

    public func get() -> Value {
        cachedObject.get()
    }

    public func put(_ value: Value) {
        continuations.withLock { continuations in
            cachedObject.put(value)
            for continuation in continuations.values {
                continuation.yield(value)
            }
        }
    }

    @discardableResult
    public func update(_ transform: (inout Value) -> Void) -> Value {
        continuations.withLock { continuations in
            let value = cachedObject.update(transform)
            for continuation in continuations.values {
                continuation.yield(value)
            }
            return value
        }
    }

    /// How many observers are being sent changes. An observer that stops
    /// (its task is cancelled) must be dropped, or it would leak.
    var observerCount: Int {
        continuations.withLock { $0.count }
    }

    public func observe() -> AsyncStream<Value> {
        let (stream, continuation) = AsyncStream.makeStream(
            of: Value.self,
            bufferingPolicy: .bufferingNewest(1)
        )
        let id = UUID()
        continuation.onTermination = { [weak self] _ in
            self?.continuations.withLock { _ = $0.removeValue(forKey: id) }
        }
        continuations.withLock { continuations in
            continuations[id] = continuation
            continuation.yield(cachedObject.get())
        }
        return stream
    }
}
