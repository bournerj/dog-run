@testable import Cache
import Synchronization
import Testing

@Suite struct RealObservableCachedObjectTests {
    private let sut = RealObservableCachedObject(cachedObject: StubCachedObject(value: "initial"))

    @Test func observeEmitsCurrentValueFirst() async {
        var iterator = sut.observe().makeAsyncIterator()

        #expect(await iterator.next() == "initial")
    }

    @Test func putUpdatesValueAndNotifiesObservers() async {
        var iterator = sut.observe().makeAsyncIterator()
        _ = await iterator.next()

        sut.put("updated")

        #expect(sut.get() == "updated")
        #expect(await iterator.next() == "updated")
    }

    @Test func updateChangesTheValueAndNotifiesObservers() async {
        var iterator = sut.observe().makeAsyncIterator()
        _ = await iterator.next()

        let saved = sut.update { $0 += "!" }

        #expect(saved == "initial!")
        #expect(sut.get() == "initial!")
        #expect(await iterator.next() == "initial!")
    }

    @Test func anObserverThatStopsIsDropped() async {
        let observing = Task {
            for await _ in sut.observe() {}
        }
        while sut.observerCount == 0 { await Task.yield() }

        observing.cancel()
        await observing.value

        #expect(sut.observerCount == 0)
    }

    @Test func putNotifiesEveryObserver() async {
        var first = sut.observe().makeAsyncIterator()
        var second = sut.observe().makeAsyncIterator()

        sut.put("updated")

        // Each stream buffers only the newest value, so "initial" is replaced.
        #expect(await first.next() == "updated")
        #expect(await second.next() == "updated")
    }
}

private final class StubCachedObject: CachedObject {
    private let value: Mutex<String>

    init(value: String) {
        self.value = Mutex(value)
    }

    func get() -> String { value.withLock { $0 } }
    func put(_ newValue: String) { value.withLock { $0 = newValue } }
    @discardableResult
    func update(_ transform: (inout String) -> Void) -> String {
        value.withLock { value in
            transform(&value)
            return value
        }
    }
}
