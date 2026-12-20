import Foundation

/// A language the frontend is translated into, by the tag the user's `language` data saves and the
/// name it calls itself (the frontend's `translationMetadata.json`).
public struct FrontendLanguage: Equatable, Hashable, Identifiable, Sendable {
    public let code: String
    public let nativeName: String

    public var id: String {
        code
    }

    public init(code: String, nativeName: String) {
        self.code = code
        self.nativeName = nativeName
    }

    /// The language of the frontend's that a tag names, the way `findAvailableLanguage` picks one
    /// for the browser's: the same tag whatever its case or separator, or else the tag's language
    /// alone. `nil` when the frontend has neither.
    public static func matching(_ tag: String) -> FrontendLanguage? {
        let normalized = tag.replacingOccurrences(of: "_", with: "-").lowercased()
        if let exact = all.first(where: { $0.code.lowercased() == normalized }) {
            return exact
        }
        let language = normalized.split(separator: "-").first.map(String.init) ?? normalized
        return all.first { $0.code.lowercased() == language }
    }

    /// Every language the frontend is translated into, as its translation metadata lists them.
    public static let all: [FrontendLanguage] = [
        FrontendLanguage(code: "af", nativeName: "Afrikaans"),
        FrontendLanguage(code: "ar", nativeName: "العربية"),
        FrontendLanguage(code: "bg", nativeName: "Български"),
        FrontendLanguage(code: "bn", nativeName: "বাংলা"),
        FrontendLanguage(code: "bs", nativeName: "Bosanski"),
        FrontendLanguage(code: "ca", nativeName: "Català"),
        FrontendLanguage(code: "cs", nativeName: "Čeština"),
        FrontendLanguage(code: "cy", nativeName: "Cymraeg"),
        FrontendLanguage(code: "da", nativeName: "Dansk"),
        FrontendLanguage(code: "de", nativeName: "Deutsch"),
        FrontendLanguage(code: "el", nativeName: "Ελληνικά"),
        FrontendLanguage(code: "en", nativeName: "English"),
        FrontendLanguage(code: "en-GB", nativeName: "English (GB)"),
        FrontendLanguage(code: "eo", nativeName: "Esperanto"),
        FrontendLanguage(code: "es", nativeName: "Español"),
        FrontendLanguage(code: "es-419", nativeName: "Español (Latin America)"),
        FrontendLanguage(code: "et", nativeName: "Eesti"),
        FrontendLanguage(code: "eu", nativeName: "Euskara"),
        FrontendLanguage(code: "fa", nativeName: "فارسی"),
        FrontendLanguage(code: "fi", nativeName: "Suomi"),
        FrontendLanguage(code: "fy", nativeName: "Frysk"),
        FrontendLanguage(code: "fr", nativeName: "Français"),
        FrontendLanguage(code: "ga", nativeName: "Gaeilge"),
        FrontendLanguage(code: "gl", nativeName: "Galego"),
        FrontendLanguage(code: "gsw", nativeName: "Schwiizerdütsch"),
        FrontendLanguage(code: "he", nativeName: "עברית"),
        FrontendLanguage(code: "hi", nativeName: "हिन्दी"),
        FrontendLanguage(code: "hr", nativeName: "Hrvatski"),
        FrontendLanguage(code: "hu", nativeName: "Magyar"),
        FrontendLanguage(code: "hy", nativeName: "Հայերեն"),
        FrontendLanguage(code: "id", nativeName: "Indonesia"),
        FrontendLanguage(code: "it", nativeName: "Italiano"),
        FrontendLanguage(code: "is", nativeName: "Íslenska"),
        FrontendLanguage(code: "ja", nativeName: "日本語"),
        FrontendLanguage(code: "ka", nativeName: "Kartuli"),
        FrontendLanguage(code: "ko", nativeName: "한국어"),
        FrontendLanguage(code: "lb", nativeName: "Lëtzebuergesch"),
        FrontendLanguage(code: "lt", nativeName: "Lietuvių"),
        FrontendLanguage(code: "lv", nativeName: "Latviešu"),
        FrontendLanguage(code: "mk", nativeName: "Македонски"),
        FrontendLanguage(code: "ml", nativeName: "മലയാളം"),
        FrontendLanguage(code: "nl", nativeName: "Nederlands"),
        FrontendLanguage(code: "nb", nativeName: "Norsk Bokmål"),
        FrontendLanguage(code: "nn", nativeName: "Norsk Nynorsk"),
        FrontendLanguage(code: "pl", nativeName: "Polski"),
        FrontendLanguage(code: "pt", nativeName: "Português"),
        FrontendLanguage(code: "pt-BR", nativeName: "Português (BR)"),
        FrontendLanguage(code: "ro", nativeName: "Română"),
        FrontendLanguage(code: "ru", nativeName: "Русский"),
        FrontendLanguage(code: "sk", nativeName: "Slovenčina"),
        FrontendLanguage(code: "sl", nativeName: "Slovenščina"),
        FrontendLanguage(code: "sr", nativeName: "Српски"),
        FrontendLanguage(code: "sr-Latn", nativeName: "Srpski"),
        FrontendLanguage(code: "sv", nativeName: "Svenska"),
        FrontendLanguage(code: "sq", nativeName: "Shqip"),
        FrontendLanguage(code: "ta", nativeName: "தமிழ்"),
        FrontendLanguage(code: "te", nativeName: "తెలుగు"),
        FrontendLanguage(code: "th", nativeName: "ภาษาไทย"),
        FrontendLanguage(code: "tr", nativeName: "Türkçe"),
        FrontendLanguage(code: "uk", nativeName: "Українська"),
        FrontendLanguage(code: "ur", nativeName: "اُردُو"),
        FrontendLanguage(code: "vi", nativeName: "Tiếng Việt"),
        FrontendLanguage(code: "zh-Hans", nativeName: "简体中文"),
        FrontendLanguage(code: "zh-Hant", nativeName: "繁體中文"),
    ]
}
