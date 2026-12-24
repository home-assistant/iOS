/// What the frontend keeps for the user that the TV follows, by its key: another device may change it.
enum TVUserData: String, CaseIterable {
    /// The order of the sidebar, and what the user hid from it.
    case sidebar
    /// The theme of their profile.
    case theme
    /// How they want words, numbers and times.
    case language
}
