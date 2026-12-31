import Foundation

/// What a control on an entity's screen does when it is used.
public indirect enum WatchEntityAction: Equatable {
    /// Calls an action on the server.
    case call(WatchEntityCommand)
    /// Asks first, on the button that was pressed.
    case confirm(title: String, WatchEntityCommand)
    /// Opens a list of choices.
    case menu(WatchEntityMenu)
    /// Asks for the alarm's code on a keypad, then calls the action with it.
    case code(WatchEntityCommand)
    /// Opens the system's text input with the current text, then calls the action with what was
    /// typed under the given key. What is typed is hidden when it is a secret, such as an alarm's
    /// code that isn't only digits.
    case text(current: String, key: String, isSecret: Bool, WatchEntityCommand)
    /// Opens the system's date and time picker.
    case editDate(WatchEntityDateEdit)
    /// Opens the vacuum's rooms.
    case rooms
    /// Switches what the screen moves: a blind's position or its tilt, the lower or the upper
    /// temperature of a thermostat that keeps a range.
    case alternate
    /// Fetches the picture again.
    case refresh
}
