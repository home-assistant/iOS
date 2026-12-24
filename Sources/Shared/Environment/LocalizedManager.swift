import Foundation

public class LocalizedManager {
    private var stringProviders = [(StringProviderRequest) -> String?]()

    init() {
        add(stringProvider: { request in
            if request.key == request.defaultValue || request.defaultValue == "" {
                // fall back to the english language version if Localizable.strings is missing this key
                // this should only happen if we don't pull new strings before cutting a release
                return Self.bundle(forTable: request.table)
                    .url(forResource: "en", withExtension: "lproj")
                    .flatMap(Bundle.init(url:))?
                    .localizedString(forKey: request.key, value: nil, table: request.table)
            } else {
                return nil
            }
        })
    }

    public struct StringProviderRequest {
        public var key: String
        public var table: String
        public var defaultValue: String
    }

    public func add(stringProvider: @escaping (StringProviderRequest) -> String?) {
        stringProviders.insert(stringProvider, at: 0)
    }

    public func frontend(_ key: String) -> String? {
        let result = string(key, "Frontend")
        guard result != key else {
            return nil
        }
        return result
    }

    public func core(_ key: String) -> String? {
        let result = string(key, "Core")
        guard result != key else {
            return nil
        }
        return result
    }

    public func string(_ key: String, _ table: String) -> String {
        let defaultValue = Self.bundle(forTable: table).localizedString(forKey: key, value: nil, table: table)
        let request = StringProviderRequest(key: key, table: table, defaultValue: defaultValue)
        let override = stringProviders.lazy.compactMap { $0(request) }.first

        if let override {
            return override
        }

        return defaultValue
    }

    /// The watch app has `Localizable.strings` in its own bundle, the only place its App Intents look for it.
    /// `Shared` doesn't carry a second copy there: in every language, it is large enough to take the watch
    /// app over the App Store's 75 MB limit.
    private static func bundle(forTable table: String) -> Bundle {
        #if os(watchOS)
        if table == "Localizable" {
            return .main
        }
        #endif
        return Bundle(for: LocalizedManager.self)
    }
}
