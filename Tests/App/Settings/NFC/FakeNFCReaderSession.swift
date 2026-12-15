#if !targetEnvironment(macCatalyst)
import CoreNFC
@testable import HomeAssistant

/// Stands in for the tag reader session: connects to whatever it is handed, failing with
/// `connectError` when one is set, and records how it was ended.
final class FakeNFCReaderSession: NFCReader.Session {
    var connectError: Error?
    private(set) var invalidationMessages: [String?] = []

    func connect(to tag: NFCTag, completionHandler: @escaping @Sendable ((any Error)?) -> Void) {
        completionHandler(connectError)
    }

    func invalidate() {
        invalidationMessages.append(nil)
    }

    func invalidate(errorMessage: String) {
        invalidationMessages.append(errorMessage)
    }
}
#endif
