/// The languages the demo offers, as the BCP 47 tags the user's profile stores.
enum DemoLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case britishEnglish = "en-GB"
    case german = "de"
    case french = "fr"
    case dutch = "nl"
    case brazilianPortuguese = "pt-BR"
    case japanese = "ja"

    var id: String {
        rawValue
    }
}
