#if !targetEnvironment(macCatalyst)
import CoreNFC
@testable import HomeAssistant
import PromiseKit
import Testing

/// Reading a tag once one is in range, through a stand-in session and tag. The simulator has no NFC
/// reader, so the reader is made without a session of its own.
@MainActor
struct NFCReaderTests {
    private let session = FakeNFCReaderSession()
    private let tag = FakeNFCMiFareTag()

    private static func message(_ url: String) throws -> NFCNDEFMessage {
        let payload = try #require(NFCNDEFPayload.wellKnownTypeURIPayload(url: URL(string: url)!))
        return NFCNDEFMessage(records: [payload])
    }

    @Test func readsTheMessageOnTheTag() throws {
        let message = try Self.message("https://www.home-assistant.io/tag/front-door")
        tag.storedMessage = message

        let reader = NFCReader { _ in }
        reader.read([.miFare(tag)], in: session)

        #expect(reader.promise.value === message)
        #expect(session.invalidationMessages == [nil])
    }

    @Test func aFailedConnectionEndsTheSessionWithItsError() {
        let failure = URLError(.cannotConnectToHost)
        session.connectError = failure

        let reader = NFCReader { _ in }
        reader.read([.miFare(tag)], in: session)

        #expect((reader.promise.error as? URLError)?.code == .cannotConnectToHost)
        #expect(session.invalidationMessages == [failure.localizedDescription])
    }

    @Test func aTagWithoutNDEFIsTurnedDown() {
        tag.status = .notSupported

        let reader = NFCReader { _ in }
        reader.read([.miFare(tag)], in: session)

        let error = NFCReader.NFCReaderError.unsupportedTag
        #expect((reader.promise.error as? NFCReader.NFCReaderError)?.errorDescription == error.errorDescription)
        #expect(session.invalidationMessages == [error.localizedDescription])
    }

    @Test func aTagWithoutNDEFReportsTheTagsOwnError() {
        tag.status = .notSupported
        tag.queryError = URLError(.badServerResponse)

        let reader = NFCReader { _ in }
        reader.read([.miFare(tag)], in: session)

        #expect((reader.promise.error as? URLError)?.code == .badServerResponse)
    }

    @Test func aFailedReadEndsTheSessionWithItsError() {
        tag.readError = URLError(.cannotDecodeContentData)

        let reader = NFCReader { _ in }
        reader.read([.miFare(tag)], in: session)

        #expect((reader.promise.error as? URLError)?.code == .cannotDecodeContentData)
        #expect(session.invalidationMessages == [URLError(.cannotDecodeContentData).localizedDescription])
    }

    @Test func aReadWithoutMessageOrErrorIsAGenericFailure() {
        let reader = NFCReader { _ in }
        reader.read([.miFare(tag)], in: session)

        let error = NFCReader.NFCReaderError.readFailed
        #expect((reader.promise.error as? NFCReader.NFCReaderError)?.errorDescription == error.errorDescription)
        #expect(session.invalidationMessages == [error.localizedDescription])
    }

    /// A session reporting a detection without a tag changes nothing.
    @Test func aDetectionWithoutATagChangesNothing() throws {
        let reader = NFCReader { _ in }
        let realSession = try #require(NFCTagReaderSession(pollingOption: .iso14443, delegate: reader, queue: nil))
        reader.tagReaderSessionDidBecomeActive(realSession)
        reader.tagReaderSession(realSession, didDetect: [])

        #expect(reader.promise.isPending)
    }

    /// The reader's own session cannot read on the simulator, and the read ends with its error.
    @Test func theSimulatorsSessionEndsTheReadUnsupported() async throws {
        let reader = NFCReader()

        let deadline = Date().addingTimeInterval(30)
        while reader.promise.isPending, Date() < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        #expect((reader.promise.error as? CoreNFC.NFCReaderError)?.code == .readerErrorUnsupportedFeature)
    }
}
#endif
