import HAKit
import SwiftUI

extension FanSpeeds {
    /// A fan's speeds as the options of a control, slowest first, each named as the frontend
    /// names it: on and off by the fan's own states, low to high by the frontend's words, and a
    /// numbered speed by its number.
    @MainActor
    static func options(step: Double?, entity: HAEntity, context: DashboardContext) -> [HAControlSelectOption] {
        (speeds(step: step) ?? []).map { speed in
            let label: String
            switch speed {
            case .on, .off: label = context.presenter.stateName(speed.id, of: entity)
            case .low: label = context.strings.fanSpeedLow
            case .medium: label = context.strings.fanSpeedMedium
            case .high: label = context.strings.fanSpeedHigh
            case let .numbered(number): label = context.presenter.format(Double(number))
            }
            return HAControlSelectOption(id: speed.id, label: label, icon: icon(for: speed, step: step))
        }
    }
}
