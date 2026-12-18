#if !os(watchOS)
import Foundation
import HAIconic

/// What the battery circle of an ``HAEnergyDistributionCard`` reads, already formatted.
public struct HAEnergyDistributionBattery: Equatable {
    /// Energy that went into the batteries, written after a ↓ in the charge colour.
    public var charged: String
    /// Energy that came out of them, written after a ↑ in the discharge colour.
    public var discharged: String
    /// The batteries' average charge, "NN %", shown beside the icon while the period includes now.
    public var stateOfCharge: String?
    /// The battery glyph for that charge (`batteryLevelIconPath`), or a full battery without one.
    public var icon: MaterialDesignIcons

    public init(
        charged: String,
        discharged: String,
        stateOfCharge: String? = nil,
        icon: MaterialDesignIcons = .batteryHighIcon
    ) {
        self.charged = charged
        self.discharged = discharged
        self.stateOfCharge = stateOfCharge
        self.icon = icon
    }
}

extension HAEnergyDistributionBattery: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
