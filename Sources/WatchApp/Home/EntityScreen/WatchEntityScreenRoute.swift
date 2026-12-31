import Foundation

/// The pages an entity's screen can push inside its sheet.
enum WatchEntityScreenRoute: Hashable {
    /// A list of choices, by its place among the lists opened so far.
    case menu(Int)
    case colors
    case colorWheel
    case colorTemperature
    case code
    case text
    case date
    case rooms
}
