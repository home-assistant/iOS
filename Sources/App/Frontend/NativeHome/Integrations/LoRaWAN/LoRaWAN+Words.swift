import Foundation
import HADashboardPanelsKit
import Shared

extension LoRaWANDeviceSupport {
    /// Why no integration makes a device of it; `nil` when one does, or for a reason this version
    /// does not know.
    var explanation: String? {
        switch self {
        case .supported, .unknown: nil
        case .missingIdentity: FrontendStrings.uiPanelConfigLorawanSupportMissingIdentity
        case .integrationNotConfigured: FrontendStrings.uiPanelConfigLorawanSupportIntegrationNotConfigured
        case .unsupportedModel: FrontendStrings.uiPanelConfigLorawanSupportUnsupportedModel
        }
    }
}

extension LoRaWANReception {
    /// How well the gateway heard the uplink, in one line, or two where a figure has no room: each
    /// stays whole.
    var signal: String {
        [
            "\(FrontendStrings.uiPanelConfigLorawanRssi): \(LoRaWANSignalUnit.decibelMilliwatts.text(rssi))",
            "\(FrontendStrings.uiPanelConfigLorawanSnr): \(LoRaWANSignalUnit.decibels.text(snr))",
        ].map { $0.replacingOccurrences(of: " ", with: "\u{00A0}") }.joined(separator: " · ")
    }
}

/// The LoRaWAN panel's counts and times, in words.
enum LoRaWANWords {
    static func connections(_ count: Int) -> String {
        FrontendStrings.format(FrontendStrings.uiPanelConfigLorawanOverviewTotalConnections, ["count": count])
    }

    static func devices(_ count: Int) -> String {
        FrontendStrings.format(FrontendStrings.uiPanelConfigLorawanOverviewDevicesCount, ["count": count])
    }

    /// How long ago something was heard, or that it was not.
    static func time(_ date: Date?, now: Date?, locale: Locale) -> String {
        date.map { HARelativeTime.text(for: $0, relativeTo: now ?? Date(), locale: locale) }
            ?? FrontendStrings.uiPanelConfigLorawanNotObserved
    }
}
