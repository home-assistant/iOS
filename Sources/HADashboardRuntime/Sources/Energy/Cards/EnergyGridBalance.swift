import Foundation

/// The figures of the "Grid energy balance" card: what was imported less what was exported, and
/// how far each half of its bar fills.
public struct EnergyGridBalance: Equatable, Sendable {
    /// What was imported and exported in kWh, rounded to Wh.
    public let imported: Double
    public let exported: Double
    /// Imported less exported: positive is a net import, drawn in the import colour.
    public let net: Double

    public init(preferences: EnergyDashboardPreferences, changes: EnergyChanges) {
        let sum = EnergySumData(preferences: preferences, changes: changes)
        self.imported = (sum.total(.fromGrid) ?? 0).frontendRounded(3)
        self.exported = (sum.total(.toGrid) ?? 0).frontendRounded(3)
        self.net = imported - exported
    }

    /// Whether more was imported than exported (or as much).
    public var isNetImport: Bool {
        net >= 0
    }

    /// How far the export half fills from the centre, from 0 to 1.
    public var exportedShare: Double {
        largest > 0 ? exported / largest : 0
    }

    /// How far the import half fills from the centre, from 0 to 1.
    public var importedShare: Double {
        largest > 0 ? imported / largest : 0
    }

    /// How far the solid net bar reaches from the centre, on the import side for a net import and
    /// the export side otherwise.
    public var netShare: Double {
        largest > 0 ? abs(net) / largest : 0
    }

    private var largest: Double {
        max(imported, exported)
    }

    /// How many digits the card shows a figure with: 2 significant ones below 0.01, else at
    /// most 2 fraction digits.
    public static func usesSignificantDigits(_ value: Double) -> Bool {
        abs(value) < 0.01
    }
}
