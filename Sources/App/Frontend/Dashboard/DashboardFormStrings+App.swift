import HADashboardUIKit
import Shared

extension DashboardFormStrings {
    /// The words of a form's fields, in the user's language.
    static var app: DashboardFormStrings {
        var strings = DashboardFormStrings()
        strings.targetFloor = L10n.NativeHome.Form.targetFloor
        strings.targetArea = L10n.NativeHome.Form.targetArea
        strings.targetLabel = L10n.NativeHome.Form.targetLabel
        strings.targetDevice = L10n.NativeHome.Form.targetDevice
        strings.targetEntity = L10n.NativeHome.Form.targetEntity
        strings.unknownItem = L10n.NativeHome.Form.unknownItem
        // A format the field fills in with what it is called.
        strings.fieldUnavailable = L10n.NativeHome.Form.fieldUnavailable("%@")
        strings.invalidJSON = L10n.NativeHome.Form.invalidJson
        return strings
    }
}
