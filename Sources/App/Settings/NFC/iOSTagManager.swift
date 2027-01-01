import Foundation
import PromiseKit
import Shared
#if !(targetEnvironment(macCatalyst) || os(macOS))
import CoreNFC
#endif

class TagActivityManager: TagManager {
    var isNFCAvailable: Bool {
        false
    }

    func readNFC() -> Promise<String> {
        .init(error: TagManagerError.nfcUnavailable)
    }

    func writeNFC(value: String) -> Promise<String> {
        .init(error: TagManagerError.nfcUnavailable)
    }

    func writeNFC(deeplink: URL, alertMessage: String) -> Promise<Void> {
        .init(error: TagManagerError.nfcUnavailable)
    }

    func handle(userActivity: NSUserActivity) -> TagManagerHandleResult {
        guard let url = userActivity.webpageURL else {
            return .unhandled
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)

        if let tag = Self.identifier(from: url) {
            let type = handledType(from: userActivity)
            if AllowedTag.contains(tag) {
                fireEvent(tag: tag).cauterize()
                return .handled(type)
            } else {
                return .requiresApproval(tag: tag, type: type)
            }
        }

        if let urlString = components?.queryItems?.first(where: { $0.name.lowercased() == "url" })?.value,
           let url = URL(string: urlString) {
            return .open(url)
        }

        return .unhandled
    }

    func handledType(from userActivity: NSUserActivity) -> TagManagerHandleResult.HandledType {
        .generic
    }

    fileprivate static func url(for identifier: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.home-assistant.io"
        components.path = "/tag/" + identifier
        return components.url!
    }

    fileprivate static func identifier(from url: URL) -> String? {
        guard isSupportedTagHost(url.host?.lowercased()) else {
            return nil
        }

        if url.pathComponents.starts(with: ["/", "tag"]) {
            // ["/", "tag", "5f0ba733-172f-430d-a7f8-e4ad940c88d7"] for example
            let value = url.pathComponents.dropFirst(2).joined(separator: "/")
            if !value.isEmpty {
                return value
            } else {
                return nil
            }
        } else {
            return nil
        }
    }

    private static func isSupportedTagHost(_ host: String?) -> Bool {
        guard let host else { return false }

        var hosts = ["www.home-assistant.io"]
        if Current.appConfiguration == .debug {
            hosts.append("next.home-assistant.io")
        }
        return hosts.contains(host)
    }
}

#if !(targetEnvironment(macCatalyst) || os(macOS))
class iOSTagManager: TagActivityManager {
    /// Starts reading a tag; tests pass a reader whose session they drive.
    var makeReader: () -> NFCReader = { NFCReader() }
    /// Starts writing the required and optional records to a tag, showing the alert message; tests pass
    /// a writer whose session they drive.
    var makeWriter: ([NFCNDEFPayload], [NFCNDEFPayload], String) -> NFCWriter = {
        NFCWriter(requiredPayload: $0, optionalPayload: $1, alertMessage: $2)
    }

    override var isNFCAvailable: Bool {
        NFCNDEFReaderSession.readingAvailable
    }

    override func readNFC() -> Promise<String> {
        let reader = makeReader()
        var readerRetain: NFCReader? = reader

        return firstly {
            reader.promise
        }.ensure {
            withExtendedLifetime(readerRetain) {
                readerRetain = nil
            }
        }.then {
            Self.identifier(from: $0)
        }
    }

    override func writeNFC(value: String) -> Promise<String> {
        guard let uriPayload = NFCNDEFPayload.wellKnownTypeURIPayload(url: Self.url(for: value)),
              let aarPayload = NFCNDEFPayload.androidPackage(payload: "io.homeassistant.companion.android") else {
            return .init(error: TagManagerError.notHomeAssistantTag)
        }

        let writer = makeWriter(
            [uriPayload],
            [aarPayload],
            L10n.Nfc.Write.startMessage(Current.device.inspecificModel())
        )
        var writerRetain: NFCWriter? = writer

        return firstly {
            writer.promise
        }.ensure {
            withExtendedLifetime(writerRetain) {
                writerRetain = nil
            }
        }.then { message in
            // we use the same logic as reading, so we can be sure the identifier is right
            Self.identifier(from: message)
        }
    }

    /// The record a deep link is written to a tag as.
    ///
    /// A tag holds the app's NFC universal link rather than the deep link itself: background tag reading
    /// only routes the `https` links the app has claimed, so a bare `homeassistant://` record is ignored
    /// on a scan.
    static func deeplinkPayload(for deeplink: URL) -> NFCNDEFPayload? {
        guard let tagURL = AppConstants.nfcTagURL(deeplink: deeplink) else {
            return nil
        }
        return NFCNDEFPayload.wellKnownTypeURIPayload(url: tagURL)
    }

    override func writeNFC(deeplink: URL, alertMessage: String) -> Promise<Void> {
        guard let uriPayload = Self.deeplinkPayload(for: deeplink) else {
            return .init(error: TagManagerError.invalidURL)
        }

        let writer = makeWriter([uriPayload], [], alertMessage)
        var writerRetain: NFCWriter? = writer

        return firstly {
            writer.promise
        }.ensure {
            withExtendedLifetime(writerRetain) {
                writerRetain = nil
            }
        }.asVoid()
    }

    override func handledType(from userActivity: NSUserActivity) -> TagManagerHandleResult.HandledType {
        let ndefRecord = userActivity.ndefMessagePayload.records.first
        if ndefRecord == nil || ndefRecord?.typeNameFormat == .empty {
            /*
             For user activities not generated by background tag reading, ndefMessagePayload returns a message
             that contains only one NFCNDEFPayload record. That record has a typeNameFormat of NFCTypeNameFormat
             */
            return .generic
        } else {
            return .nfc
        }
    }

    static func identifier(from message: NFCNDEFMessage) -> Promise<String> {
        firstly {
            .value(message.records)
        }.compactMapValues { payload in
            payload.wellKnownTypeURIPayload()
        }.compactMapValues { url -> String? in
            Self.identifier(from: url)
        }.map {
            if let value = $0.first {
                return value
            } else {
                throw TagManagerError.notHomeAssistantTag
            }
        }
    }
}
#endif
