import Foundation

public class LocalizedManager {
    private var stringProviders = [(StringProviderRequest) -> String?]()

    init() {
        add(stringProvider: { request in
            if request.key == request.defaultValue || request.defaultValue == "" {
                // fall back to the english language version if Localizable.strings is missing this key
                // this should only happen if we don't pull new strings before cutting a release
                return Self.english(request.key, request.table)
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

    /// A string of the frontend for its generated accessor, which reads what it gets as a format: the
    /// frontend writes a percent sign as it is, and an apostrophe as two.
    ///
    /// The app can't correct the frontend's translations, and a few have an argument the English
    /// doesn't, which nothing would fill in. The English is used instead of those.
    public func frontendFormat(_ key: String, _ table: String) -> String {
        var text = string(key, table)
        if text.contains("{"), let english = Self.english(key, table), english != key,
           !FrontendMessageFormatter.arguments(in: text)
           .isSubset(of: FrontendMessageFormatter.arguments(in: english)) {
            text = english
        }
        return text
            .replacingOccurrences(of: "''", with: "'")
            .replacingOccurrences(of: "%", with: "%%")
    }

    /// The frontend's English messages with plurals, as their accessors return them.
    static func englishFrontendPlurals() -> Set<String> {
        let messages = bundle(forTable: "Frontend")
            .url(forResource: "Frontend", withExtension: "strings", subdirectory: nil, localization: "en")
            .flatMap { NSDictionary(contentsOf: $0) as? [String: String] } ?? [:]
        return Set(
            messages.values.filter { $0.contains("plural,") }
                .map { $0.replacingOccurrences(of: "''", with: "'") }
        )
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

    private static func english(_ key: String, _ table: String) -> String? {
        bundle(forTable: table)
            .url(forResource: "en", withExtension: "lproj")
            .flatMap(Bundle.init(url:))?
            .localizedString(forKey: key, value: nil, table: table)
    }

    /// The watch app has its own, much smaller `Localizable.strings`: in every language, the app's one is
    /// large enough to take it over the App Store's 75 MB limit. It is in the watch app's bundle, the only
    /// place its App Intents look for it. `Tools/watch_strings.py` cuts it out of the app's.
    private static func bundle(forTable table: String) -> Bundle {
        #if os(watchOS)
        if table == "Localizable" {
            return .main
        }
        #endif
        return Bundle(for: LocalizedManager.self)
    }
}
