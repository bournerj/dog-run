import Cache
import Foundation
import Testing

@Suite struct FileCachedObjectTests {
    private let fileURL = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).json")

    @Test func returnsDefaultValueWhenNothingIsStored() {
        let sut = FileCachedObject(fileURL: fileURL, defaultValue: [1, 2])

        #expect(sut.get() == [1, 2])
    }

    @Test func updateChangesAndPersistsTheValue() {
        let sut = FileCachedObject(fileURL: fileURL, defaultValue: [1])

        let saved = sut.update { $0.append(2) }

        #expect(saved == [1, 2])
        #expect(FileCachedObject(fileURL: fileURL, defaultValue: [Int]()).get() == [1, 2])
    }

    @Test func readsAgainWhenAnotherProcessHasSaved() throws {
        let sut = FileCachedObject(fileURL: fileURL, defaultValue: [1])
        _ = sut.get()

        // A widget or an intent, in another process, saves its own copy.
        try Thread.sleep(forTimeInterval: 0.01)
        FileCachedObject(fileURL: fileURL, defaultValue: [Int]()).put([7, 8])

        #expect(sut.get() == [7, 8])
        #expect(sut.update { $0.append(9) } == [7, 8, 9])
    }

    @Test func concurrentUpdatesAreNotLost() async {
        let sut = FileCachedObject(fileURL: fileURL, defaultValue: 0)

        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<100 {
                group.addTask { sut.update { $0 += 1 } }
            }
        }

        #expect(sut.get() == 100)
    }

    @Test func theProviderCreatesItsFolderIncludingMissingParents() {
        let directory = URL.temporaryDirectory.appending(path: "\(UUID().uuidString)/nested/cache")
        defer { try? FileManager.default.removeItem(at: directory.deletingLastPathComponent().deletingLastPathComponent()) }

        FileCacheProvider(directory: directory).makeCachedObject(fileName: "numbers", defaultValue: [Int]()).put([5])

        let reloaded = FileCacheProvider(directory: directory).makeCachedObject(fileName: "numbers", defaultValue: [Int]())
        #expect(reloaded.get() == [5])
    }

    @Test func persistsValuesAcrossInstances() {
        FileCachedObject(fileURL: fileURL, defaultValue: [Int]()).put([3, 4])

        let reloaded = FileCachedObject(fileURL: fileURL, defaultValue: [Int]())

        #expect(reloaded.get() == [3, 4])
    }
}
