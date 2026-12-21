#if !targetEnvironment(macCatalyst)
import CoreNFC
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import Testing

/// Writing a tag once one is in range, through a stand-in session and tag. The simulator has no NFC
/// reader, so the writer is made without a session of its own.
@MainActor
struct NFCWriterTests {
    private let session = FakeNFCWriterSession()
    private let tag = FakeNFCMiFareTag()
    private let uri: NFCNDEFPayload
    private let android: NFCNDEFPayload

    init() throws {
        self.uri = try #require(NFCNDEFPayload.wellKnownTypeURIPayload(
            url: URL(string: "https://www.home-assistant.io/tag/front-door")!
        ))
        self.android = try #require(NFCNDEFPayload.androidPackage(payload: "io.homeassistant.companion.android"))
    }

    private func writer() -> NFCWriter {
        NFCWriter(requiredPayload: [uri], optionalPayload: [android], alertMessage: "Hold near the tag") { _, _ in }
    }

    @Test func writesBothRecordsWhenTheTagHasRoom() throws {
        let writer = writer()
        writer.write(to: [tag], in: session)

        let written = try #require(writer.promise.value)
        #expect(written.records.count == 2)
        #expect(tag.writtenMessages.map(\.records.count) == [2])
        #expect(session.alertMessage == L10n.Nfc.Write.successMessage)
        #expect(session.invalidationMessages == [nil])
    }

    @Test func writesOnlyTheRequiredRecordWhenTheTagIsSmall() throws {
        tag.capacity = NFCNDEFMessage(records: [uri]).length

        let writer = writer()
        writer.write(to: [tag], in: session)

        let written = try #require(writer.promise.value)
        #expect(written.records.count == 1)
    }

    @Test func aTagTooSmallForTheRequiredRecordIsTurnedDown() {
        tag.capacity = 1

        let writer = writer()
        writer.write(to: [tag], in: session)

        guard case let .insufficientCapacity(required, available)? = writer.promise.error as? NFCWriter.NFCWriterError else {
            Issue.record("Expected the capacity error, got \(String(describing: writer.promise.error))")
            return
        }
        #expect(required == NFCNDEFMessage(records: [uri]).length)
        #expect(available == 1)
        #expect(tag.writtenMessages.isEmpty)
        #expect(session.invalidationMessages.count == 1)
    }

    @Test func aFailedWriteEndsTheSessionWithItsError() {
        tag.writeError = URLError(.cannotWriteToFile)

        let writer = writer()
        writer.write(to: [tag], in: session)

        #expect((writer.promise.error as? URLError)?.code == .cannotWriteToFile)
        #expect(session.invalidationMessages == [URLError(.cannotWriteToFile).localizedDescription])
    }

    @Test func aReadOnlyTagIsTurnedDown() {
        tag.status = .readOnly

        let writer = writer()
        writer.write(to: [tag], in: session)

        let error = NFCWriter.NFCWriterError.notWritable
        #expect((writer.promise.error as? NFCWriter.NFCWriterError)?.errorDescription == error.errorDescription)
        #expect(session.invalidationMessages == [error.localizedDescription])
    }

    @Test func aTagWithoutNDEFIsTurnedDown() {
        tag.status = .notSupported

        let writer = writer()
        writer.write(to: [tag], in: session)

        let error = NFCWriter.NFCWriterError.invalidFormat
        #expect((writer.promise.error as? NFCWriter.NFCWriterError)?.errorDescription == error.errorDescription)
        #expect(session.invalidationMessages == [error.localizedDescription])
    }

    @Test func aFailedStatusQueryEndsTheSessionWithItsError() {
        tag.queryError = URLError(.badServerResponse)

        let writer = writer()
        writer.write(to: [tag], in: session)

        #expect((writer.promise.error as? URLError)?.code == .badServerResponse)
        #expect(tag.writtenMessages.isEmpty)
    }

    /// A tag that could not be connected to is let go, and the session polls for the next one.
    @Test func aFailedConnectionKeepsPolling() {
        session.connectError = URLError(.cannotConnectToHost)

        let writer = writer()
        writer.write(to: [tag], in: session)

        #expect(writer.promise.isPending)
        #expect(session.restartCount == 1)
        #expect(session.invalidationMessages.isEmpty)
    }

    /// A session reporting a detection without a tag, or messages it does not read, changes nothing.
    @Test func aDetectionWithoutATagChangesNothing() {
        let writer = writer()
        let realSession = NFCNDEFReaderSession(delegate: writer, queue: nil, invalidateAfterFirstRead: false)
        writer.readerSessionDidBecomeActive(realSession)
        writer.readerSession(realSession, didDetectNDEFs: [])
        writer.readerSession(realSession, didDetect: [])

        #expect(writer.promise.isPending)
    }

    /// The simulator cannot write: depending on its iOS it gives the writer no session, or one that it
    /// ends straight away. Either way the write ends unsupported.
    @Test func theSimulatorsSessionEndsTheWriteUnsupported() async throws {
        let writer = NFCWriter(requiredPayload: [uri], optionalPayload: [], alertMessage: "Hold near the tag")

        let deadline = Date().addingTimeInterval(30)
        while writer.promise.isPending, Date() < deadline {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        #expect((writer.promise.error as? CoreNFC.NFCReaderError)?.code == .readerErrorUnsupportedFeature)
    }
}
#endif
