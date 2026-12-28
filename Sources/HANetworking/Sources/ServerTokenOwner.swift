import Foundation

/// Whose session the token of a server belongs to, on a watch.
///
/// A watch used to share its iPhone's. One that signed in itself keeps its own, whatever the iPhone sends
/// it. Kept in the server's settings, so that it is stored in one step with the token it is about. The
/// iPhone never sets it.
public enum ServerTokenOwner: String, CaseIterable, SettingValue {
    case iPhone
    case watch

    public static var defaultSettingValue: Self { .iPhone }
}
