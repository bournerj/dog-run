import Foundation
import Testing
@testable import Cache

@Suite struct StorageMigrationTests {
    private let source: URL
    private let destination: URL

    init() throws {
        let root = URL.temporaryDirectory.appending(path: "migration-\(UUID().uuidString)")
        source = root.appending(path: "source")
        destination = root.appending(path: "destination")
        try FileManager.default.createDirectory(at: source, withIntermediateDirectories: true)
    }

    private func write(_ text: String, named name: String, in directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(text.utf8).write(to: directory.appending(path: name))
    }

    private func read(_ name: String, in directory: URL) -> String? {
        (try? Data(contentsOf: directory.appending(path: name))).flatMap { String(data: $0, encoding: .utf8) }
    }

    @Test func movesJSONFilesAndLeavesOthersAlone() throws {
        try write("a", named: "lists.json", in: source)
        try write("b", named: "welcome.json", in: source)
        try write("c", named: "notes.txt", in: source)

        let moved = StorageMigration.moveJSONFiles(from: source, to: destination)

        #expect(moved == ["lists.json", "welcome.json"])
        #expect(read("lists.json", in: destination) == "a")
        #expect(read("notes.txt", in: source) == "c")
        #expect(read("lists.json", in: source) == nil)
    }

    @Test func neverOverwritesAFileTheDestinationAlreadyHas() throws {
        try write("old", named: "lists.json", in: source)
        try write("new", named: "lists.json", in: destination)

        let moved = StorageMigration.moveJSONFiles(from: source, to: destination)

        #expect(moved.isEmpty)
        #expect(read("lists.json", in: destination) == "new")
    }

    @Test func runningItTwiceDoesNothingTheSecondTime() throws {
        try write("a", named: "lists.json", in: source)

        StorageMigration.moveJSONFiles(from: source, to: destination)

        #expect(StorageMigration.moveJSONFiles(from: source, to: destination).isEmpty)
    }

    @Test func doesNothingWhenSourceAndDestinationAreTheSame() throws {
        try write("a", named: "lists.json", in: source)

        #expect(StorageMigration.moveJSONFiles(from: source, to: source).isEmpty)
        #expect(read("lists.json", in: source) == "a")
    }

    @Test func doesNothingWhenThereIsNoSourceFolder() {
        let missing = source.appending(path: "nope")

        #expect(StorageMigration.moveJSONFiles(from: missing, to: destination).isEmpty)
    }
}
