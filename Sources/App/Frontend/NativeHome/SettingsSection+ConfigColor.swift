import Shared
import SwiftUI

extension SettingsSection {
    /// The colour of the discs the group's entries have their icons on where the app's settings
    /// are listed among Home Assistant's, in the way of the frontend's settings.
    var configColor: Color {
        switch self {
        case .customizeExperience: Color(hex: "#8E24AA")
        case .stayInformed: Color(hex: "#E48629")
        case .shareFromDevice: Color(hex: "#518C43")
        case .quickAccess: Color(hex: "#0D47A1")
        case .otherDevices: Color(hex: "#00838F")
        case .privacySecurity: Color(hex: "#4A5963")
        case .helpSupport: Color(hex: "#5A87FA")
        case .alerts: Color(hex: "#B1345C")
        case .appLabs: Color(hex: "#7C4DFF")
        }
    }
}
