import Foundation
@testable import Shared
import Testing
@testable import TVApp

struct TVMediaAddressTests {
    private actor Log {
        private(set) var sent: [(command: DashboardServerCommand, data: String)] = []

        func add(_ command: DashboardServerCommand, _ data: String) {
            sent.append((command, data))
        }
    }

    @Test func asksTheServerWhereAPictureIs() async throws {
        let log = Log()
        let media = TVMediaAddress { command, data in
            await log.add(command, data)
            return #"{"url":"/api/image/serve/1/original","mime_type":"image/jpeg"}"#
        }
        let address = await media.resolve("media-source://image_upload/1")
        #expect(address == "/api/image/serve/1/original")
        let sent = await log.sent
        #expect(sent.map(\.command.rawValue) == ["media_source/resolve_media"])
        let fields = try JSONDecoder().decode([String: String].self, from: Data(#require(sent.first?.data).utf8))
        #expect(fields == ["media_content_id": "media-source://image_upload/1"])
    }

    @Test(arguments: [nil, "", "nonsense", "[]", #"{"mime_type":"image/jpeg"}"#])
    func aReplyWithoutAnAddressIsNone(reply: String?) async {
        let media = TVMediaAddress { _, _ in reply }
        let address = await media.resolve("media-source://image_upload/1")
        #expect(address == nil)
    }

    @Test func aServerThatDoesNotAnswerIsNone() async {
        let media = TVMediaAddress { _, _ in throw URLError(.timedOut) }
        let address = await media.resolve("media-source://image_upload/1")
        #expect(address == nil)
    }
}
