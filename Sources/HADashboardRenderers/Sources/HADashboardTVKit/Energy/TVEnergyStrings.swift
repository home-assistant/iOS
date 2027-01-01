#if os(tvOS)
/// The words of the energy cards. Whoever shows them hands these over in the user's language; the defaults
/// are English, for previews and tests.
public struct TVEnergyStrings {
    public var notSetUp = "The energy dashboard has not been set up yet."
    public var failed = "The energy statistics could not be read."
    public var noData = "There is no data for this period."
    /// On a flow diagram of this moment.
    public var nothingNow = "Nothing is being used right now."

    // The sources, and what the cards say of them.
    public var home = "Home"
    public var grid = "Grid"
    public var solar = "Solar"
    public var battery = "Battery"
    public var gas = "Gas"
    public var water = "Water"
    public var used = "Used"
    public var other = "Other"
    public var untrackedConsumption = "Untracked consumption"
    public var overReportedConsumption = "Over-reported consumption"
    public var solarTotal = "Solar total"
    public var batteryTotal = "Battery total"
    public var gridTotal = "Grid total"
    public var gasTotal = "Gas total"
    public var waterTotal = "Water total"
    public var totalCosts = "Total costs"
    public var imported: (_ name: String) -> String = { "\($0) imported" }
    public var exported: (_ name: String) -> String = { "\($0) exported" }
    public var charged: (_ name: String) -> String = { "\($0) charged" }
    public var discharged: (_ name: String) -> String = { "\($0) discharged" }
    public var consumed: (_ name: String) -> String = { "\($0) consumed" }
    public var production: (_ name: String) -> String = { "Production \($0)" }
    public var untracked: (_ name: String) -> String = { "\($0) (untracked)" }

    // The period.
    public var day = "Day"
    public var week = "Week"
    public var month = "Month"
    public var year = "Year"
    public var now = "Now"
    public var previous = "Previous"
    public var next = "Next"
    public var compare = "Compare"
    public var combineSources = "Combine sources"
    public var compareInfo: (_ period: String, _ compared: String) -> String = {
        "You are comparing the period \($0) with the period \($1)"
    }

    // What the cards are called, and their totals.
    public var total: (_ amount: String) -> String = { "Total \($0)" }
    public var totalProduced: (_ amount: String) -> String = { "Total produced \($0)" }
    public var netCost: (_ amount: String) -> String = { "Net grid cost \($0)" }
    /// Under the distribution, whose dots move.
    public var distributionHint = "Moving dots show which way the energy goes"
    public var returnedToGrid = "Returned"
    public var netImport: (_ amount: String) -> String = { "Net energy imported: \($0)" }
    public var netExport: (_ amount: String) -> String = { "Net energy exported: \($0)" }
    public var source = "Source"
    public var energy = "Energy"
    public var cost = "Cost"
    public var previousEnergy = "Previous energy"
    public var previousCost = "Previous cost"

    /// The gauges.
    public var gauge: (_ text: EnergyGaugeText) -> String = { text in
        switch text {
        case .netReturnedGrid: "Net exported to the grid"
        case .netConsumedGrid: "Net imported from the grid"
        case .selfConsumedSolar: "Self-consumed solar energy"
        case .selfSufficiency: "Self-sufficiency"
        case .lowCarbonConsumed: "Low-carbon electricity consumed"
        case .notProducedSolar: "You have not produced any solar energy"
        case .entityNotFound: "Entity not found"
        default: "It could not be calculated"
        }
    }

    public init() {}
}
#endif
