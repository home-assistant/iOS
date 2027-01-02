import CoreServices
import Foundation
import PromiseKit

public struct ItemProviderRequest<Type> {
    let utType: String
    let decode: (Data) -> Type?

    init(_ utType: CFString, decode: @escaping (Data) -> Type?) {
        self.utType = utType as String
        self.decode = decode
    }

    func value(from item: Any?) -> Type? {
        #if os(macOS)
        // The Mac hands over the data of an item, where iOS makes the object of it.
        if let data = item as? Data {
            return decode(data)
        }
        #endif
        return item as? Type
    }

    public static var url: ItemProviderRequest<URL> {
        .init(kUTTypeURL) { URL(dataRepresentation: $0, relativeTo: nil) }
    }

    public static var text: ItemProviderRequest<String> {
        .init(kUTTypeText) { String(data: $0, encoding: .utf8) }
    }
}

public extension NSItemProvider {
    func item<T>(for request: ItemProviderRequest<T>) -> Promise<T> {
        Promise { seal in
            loadItem(forTypeIdentifier: request.utType, completionHandler: { value, error in
                seal.resolve(request.value(from: value), error)
            })
        }
    }
}

public extension NSExtensionContext {
    func inputItemAttachments<T>(for request: ItemProviderRequest<T>) -> Guarantee<[T]> {
        let extensionItems = inputItems.compactMap { $0 as? NSExtensionItem }
        let attachments = extensionItems
            .flatMap { $0.attachments ?? [] }
            .map { $0.item(for: request) }

        return when(resolved: attachments).compactMapValues {
            switch $0 {
            case let .fulfilled(value): return value
            case .rejected: return nil
            }
        }
    }
}
