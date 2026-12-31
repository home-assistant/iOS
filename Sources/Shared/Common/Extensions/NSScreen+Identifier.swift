#if os(macOS)
import AppKit

extension NSScreen {
    /// The display's UUID, the same one the Catalyst app reports.
    var haIdentifier: String {
        guard let displayID = deviceDescription[.init("NSScreenNumber")] as? CGDirectDisplayID,
              let uuid = CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue() else {
            return "(error)"
        }
        return CFUUIDCreateString(nil, uuid) as String
    }
}
#endif
