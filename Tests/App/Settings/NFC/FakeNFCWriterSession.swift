#if !targetEnvironment(macCatalyst)
import CoreNFC
@testable import HomeAssistant

/// Stands in for the NDEF reader session a write runs in: connects to whatever it is handed, failing
/// with `connectError` when one is set, and records how it was restarted or ended.
final class FakeNFCWriterSession: NFCWriter.Session {
    var alertMessage = ""
    var connectError: Error?
    private(set) var restartCount = 0
    private(set) var invalidationMessages: [String?] = []

    func connect(to tag: any NFCNDEFTag, completionHandler: @escaping @Sendable ((any Error)?) -> Void) {
        completionHandler(connectError)
    }

    func restartPolling() {
        restartCount += 1
    }

    func invalidate() {
        invalidationMessages.append(nil)
    }

    func invalidate(errorMessage: String) {
        invalidationMessages.append(errorMessage)
    }
}
#endif
