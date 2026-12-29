import Foundation

/// The plural form a language uses for a whole number, named as in the frontend's messages.
enum FrontendPluralCategory: String {
    case zero
    case one
    case two
    case few
    case many
    case other

    /// The CLDR rules of the languages the app is translated to. A language that is not listed
    /// tells one from the rest, as most do.
    init(count: Int, language: String) {
        let count = abs(count)
        let endsInFew = (2 ... 4).contains(count % 10) && !(12 ... 14).contains(count % 100)

        switch language.lowercased().prefix(while: { $0 != "-" && $0 != "_" }) {
        case "id", "ja", "ko", "vi", "zh":
            self = .other
        case "fr", "pt":
            self = count <= 1 ? .one : .other
        case "pl":
            self = count == 1 ? .one : endsInFew ? .few : .many
        case "ru", "uk":
            self = count % 10 == 1 && count % 100 != 11 ? .one : endsInFew ? .few : .many
        case "cs":
            self = count == 1 ? .one : (2 ... 4).contains(count) ? .few : .other
        case "sl":
            self = [1: .one, 2: .two, 3: .few, 4: .few][count % 100] ?? .other
        case "he":
            self = [1: .one, 2: .two][count] ?? .other
        case "cy":
            self = [0: .zero, 1: .one, 2: .two, 3: .few, 6: .many][count] ?? .other
        default:
            self = count == 1 ? .one : .other
        }
    }
}
