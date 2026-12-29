import Shared
import SwiftUI

struct WidgetOptimisticToggle: Hashable, Encodable {
    let isOn: Bool
    let onColor: Color
    let offColor: Color

    init?(domain: Domain?, state: WidgetEntityState?, customColor: Color? = nil) {
        guard let domain, Self.supports(domain), let state,
              let current = Domain.State(rawValue: state.rawState),
              current == .on || current == .off else { return nil }
        let on = Domain.State.on.rawValue
        let off = Domain.State.off.rawValue
        self.isOn = current == .on
        self.onColor = state.iconColor(domain: domain, customColor: customColor, stateOverride: on)
        self.offColor = state.iconColor(domain: domain, customColor: customColor, stateOverride: off)
    }

    static func supports(_ domain: Domain) -> Bool {
        switch domain {
        case .light, .switch, .inputBoolean, .fan:
            return true
        default:
            return false
        }
    }
}
