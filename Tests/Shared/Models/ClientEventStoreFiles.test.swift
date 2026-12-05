import Foundation
@testable import Shared
import SharedTesting
import Testing

/// How the client event store copes with a file it cannot use: damaged content is skipped rather
/// than failing the whole read, and a file that cannot be written is left alone.
@Suite(.isolatedEnvironment)
struct ClientEventStoreFilesTests {
    private func temporaryFile() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("client-events-\(UUID().uuidString).json")
    }

    private func line(_ text: String) throws -> String {
        try String(decoding: JSONEncoder().encode(ClientEvent(text: text, type: .networkRequest)), as: UTF8.self)
    }

    @Test func anUndecodableLineIsSkipped() throws {
        let file = temporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }
        try Data("not json\n\(line("kept"))\n".utf8).write(to: file)

        #expect(ClientEventStore(fileURL: file).getEvents().map(\.text) == ["kept"])
    }

    @Test func aDamagedLegacyArrayReadsAsEmpty() throws {
        let file = temporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }
        try Data("[{\"broken\"".utf8).write(to: file)

        #expect(ClientEventStore(fileURL: file).getEvents().isEmpty)
    }

    @Test func aFileInAMissingDirectoryIsNeverCreated() throws {
        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent("missing-\(UUID().uuidString)", isDirectory: true)
            .appendingPathComponent("events.json")
        let store = ClientEventStore(fileURL: file)

        store.addEvent(ClientEvent(text: "dropped", type: .networkRequest))
        store.clearAllEvents()

        #expect(store.getEvents().isEmpty)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }
}
