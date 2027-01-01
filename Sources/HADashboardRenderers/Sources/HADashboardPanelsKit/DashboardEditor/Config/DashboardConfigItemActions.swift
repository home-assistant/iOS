/// What the menu of a row offers beside moving and deleting it.
struct DashboardConfigItemActions: OptionSet {
    let rawValue: Int

    /// Another one like it, right after it.
    static let duplicate = Self(rawValue: 1 << 0)
    /// Another one like it, after all the others.
    static let duplicateAtEnd = Self(rawValue: 1 << 1)
    static let copy = Self(rawValue: 1 << 2)
    static let cut = Self(rawValue: 1 << 3)
}
