/// A case of one of the package's enums: its Swift name and how the server spells it.
struct RawValueRow: Identifiable {
    let name: String
    let rawValue: String

    var id: String {
        rawValue
    }
}
