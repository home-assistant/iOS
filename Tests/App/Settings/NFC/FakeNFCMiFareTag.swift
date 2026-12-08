#if !targetEnvironment(macCatalyst)
import CoreNFC
import Foundation

/// A MIFARE tag held in range, answering every NDEF request straight away with what the test set up,
/// and recording what was written to it.
final class FakeNFCMiFareTag: NSObject, NFCMiFareTag {
    var status: NFCNDEFStatus = .readWrite
    var capacity = 1024
    var queryError: Error?
    var storedMessage: NFCNDEFMessage?
    var readError: Error?
    var writeError: Error?
    private(set) var writtenMessages: [NFCNDEFMessage] = []

    // MARK: - NFCNDEFTag

    func queryNDEFStatus(completionHandler: @escaping (NFCNDEFStatus, Int, Error?) -> Void) {
        completionHandler(status, capacity, queryError)
    }

    func readNDEF(completionHandler: @escaping (NFCNDEFMessage?, Error?) -> Void) {
        completionHandler(storedMessage, readError)
    }

    func writeNDEF(_ ndefMessage: NFCNDEFMessage, completionHandler: @escaping (Error?) -> Void) {
        if writeError == nil {
            writtenMessages.append(ndefMessage)
        }
        completionHandler(writeError)
    }

    func writeLock(completionHandler: @escaping (Error?) -> Void) {
        completionHandler(nil)
    }

    // MARK: - NFCTag

    var type: __NFCTagType { .miFare }
    var session: NFCReaderSessionProtocol? { nil }
    var isAvailable: Bool { true }

    func asNFCISO15693Tag() -> NFCISO15693Tag? { nil }
    func asNFCISO7816Tag() -> NFCISO7816Tag? { nil }
    func asNFCFeliCaTag() -> NFCFeliCaTag? { nil }
    func asNFCMiFareTag() -> NFCMiFareTag? { self }

    // MARK: - NFCMiFareTag

    var mifareFamily: NFCMiFareFamily { .ultralight }
    var identifier: Data { Data([0x04, 0x01, 0x02, 0x03]) }
    var historicalBytes: Data? { nil }

    func sendMiFareCommand(commandPacket command: Data, completionHandler: @escaping (Data, Error?) -> Void) {
        completionHandler(Data(), nil)
    }

    func sendMiFareISO7816Command(
        _ apdu: NFCISO7816APDU,
        completionHandler: @escaping (Data, UInt8, UInt8, Error?) -> Void
    ) {
        completionHandler(Data(), 0x90, 0x00, nil)
    }

    // MARK: - NSSecureCoding, NSCopying

    static var supportsSecureCoding: Bool { true }

    override init() {
        super.init()
    }

    init?(coder: NSCoder) {
        super.init()
    }

    func encode(with coder: NSCoder) {}

    func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}
#endif
