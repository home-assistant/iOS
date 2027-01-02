#if canImport(CoreNFC)
#if !(targetEnvironment(macCatalyst) || os(macOS))
import CoreNFC
import Foundation
import PromiseKit
import Shared

class NFCWriter: NSObject, NFCNDEFReaderSessionDelegate {
    /// What writing a tag asks of its session: `NFCNDEFReaderSession`, or a stand-in in tests.
    protocol Session: AnyObject {
        var alertMessage: String { get set }
        func connect(to tag: any NFCNDEFTag, completionHandler: @escaping @Sendable ((any Error)?) -> Void)
        func restartPolling()
        func invalidate()
        func invalidate(errorMessage: String)
    }

    private var readerSession: NFCNDEFReaderSession!
    public let promise: Promise<NFCNDEFMessage>
    private let seal: Resolver<NFCNDEFMessage>
    private let requiredMessage: NFCNDEFMessage
    private let optionalMessage: NFCNDEFMessage

    enum NFCWriterError: LocalizedError {
        case invalidFormat
        case notWritable
        case insufficientCapacity(required: Int, available: Int)

        var errorDescription: String? {
            switch self {
            case .notWritable:
                return L10n.Nfc.Write.Error.notWritable
            case let .insufficientCapacity(required: required, available: available):
                return L10n.Nfc.Write.Error.capacity(required, available)
            case .invalidFormat:
                return L10n.Nfc.Write.Error.invalidFormat
            }
        }
    }

    /// - Parameter beginSession: Starts the writer's session showing the alert message; tests pass one
    ///   that starts nothing.
    init(
        requiredPayload: [NFCNDEFPayload],
        optionalPayload: [NFCNDEFPayload],
        alertMessage: String,
        beginSession: (NFCWriter, String) -> Void = { $0.beginSession(alertMessage: $1) }
    ) {
        self.requiredMessage = NFCNDEFMessage(records: requiredPayload)
        self.optionalMessage = NFCNDEFMessage(records: requiredPayload + optionalPayload)
        (self.promise, self.seal) = Promise<NFCNDEFMessage>.pending()

        super.init()
        beginSession(self, alertMessage)
    }

    private func beginSession(alertMessage: String) {
        readerSession = NFCNDEFReaderSession(
            delegate: self,
            queue: nil,
            invalidateAfterFirstRead: false
        )
        // Where there is no NFC to write with, CoreNFC hands back no session at all, whatever the
        // initializer's type says, rather than one that fails.
        guard readerSession != nil else {
            seal.reject(CoreNFC.NFCReaderError(.readerErrorUnsupportedFeature))
            return
        }
        readerSession.alertMessage = alertMessage
        readerSession.begin()
    }

    func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {}

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        seal.reject(error)
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        // Do not add code in this function. This method isn't called
        // when you provide `reader(_:didDetect:)`.
    }

    static func message(
        for capacity: Int,
        required: NFCNDEFMessage,
        optional: NFCNDEFMessage
    ) throws -> NFCNDEFMessage {
        if capacity >= optional.length {
            return optional
        } else if capacity >= required.length {
            return required
        } else {
            throw NFCWriterError.insufficientCapacity(
                required: required.length,
                available: capacity
            )
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [NFCNDEFTag]) {
        write(to: tags, in: session)
    }

    func write(to tags: [NFCNDEFTag], in session: Session) {
        guard let tag = tags.first else {
            return
        }

        session.connect(to: tag) { [seal, requiredMessage, optionalMessage] error in
            if error != nil {
                session.restartPolling()
                return
            }

            tag.queryNDEFStatus { status, capacity, error in
                if let error {
                    session.invalidate(errorMessage: error.localizedDescription)
                    seal.reject(error)
                    return
                }

                switch status {
                case .readWrite:
                    let message: NFCNDEFMessage

                    do {
                        message = try Self.message(for: capacity, required: requiredMessage, optional: optionalMessage)
                    } catch {
                        session.invalidate(errorMessage: error.localizedDescription)
                        seal.reject(error)
                        return
                    }

                    tag.writeNDEF(message) { error in
                        if let error {
                            session.invalidate(errorMessage: error.localizedDescription)
                            seal.reject(error)
                        } else {
                            session.alertMessage = L10n.Nfc.Write.successMessage
                            session.invalidate()
                            seal.fulfill(message)
                        }
                    }
                case .readOnly:
                    let error = NFCWriterError.notWritable
                    session.invalidate(errorMessage: error.localizedDescription)
                    seal.reject(error)
                // swiftlint:disable:next fallthrough
                case .notSupported: fallthrough
                @unknown default:
                    let error = NFCWriterError.invalidFormat
                    session.invalidate(errorMessage: error.localizedDescription)
                    seal.reject(error)
                }
            }
        }
    }
}

extension NFCNDEFReaderSession: NFCWriter.Session {}
#endif
#endif
