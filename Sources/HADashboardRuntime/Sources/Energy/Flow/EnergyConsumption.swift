import Foundation

/// Where electricity went, part by part and over the whole stretch: the frontend's
/// `computeConsumptionData`.
public struct EnergyConsumption: Equatable, Sendable {
    /// The flows of each part, by its start.
    public let byStart: [Date: EnergyFlows]
    /// The flows summed over the stretch.
    public let total: EnergyFlows

    public init(byStart: [Date: EnergyFlows], total: EnergyFlows) {
        self.byStart = byStart
        self.total = total
    }

    public init(_ data: EnergySumData) {
        let measured = data.hasMeasuredBatteryFlows
        let toBattery: EnergySumSeries = measured ? .toBatteryTotals : .toBattery
        let fromBattery: EnergySumSeries = measured ? .fromBatteryTotals : .fromBattery
        var byStart: [Date: EnergyFlows] = [:]
        var total = EnergyFlows()
        for start in data.timestamps {
            var flows = EnergyFlows.split(
                EnergyFlowInput(
                    fromGrid: data.value(.fromGrid, at: start),
                    toGrid: data.value(.toGrid, at: start),
                    solar: data.value(.solar, at: start),
                    toBattery: data.value(toBattery, at: start),
                    fromBattery: data.value(fromBattery, at: start)
                ),
                measured: measured ? EnergyMeasuredBatteryFlows(
                    gridToBattery: data.value(.gridToBattery, at: start) ?? 0,
                    solarToBattery: data.value(.solarToBattery, at: start) ?? 0,
                    batteryToHome: data.value(.batteryToHome, at: start) ?? 0,
                    batteryToGrid: data.value(.batteryToGrid, at: start) ?? 0
                ) : nil
            )
            // A home meter stands for what the home used, where it read anything.
            if let home = data.series[.home]?[start] {
                flows.usedTotal = max(home, 0)
            }
            byStart[start] = flows
            total = total + flows
        }
        self.init(byStart: byStart, total: total)
    }

    /// The flows of one part; all 0 for a part nothing grew in.
    public subscript(start: Date) -> EnergyFlows {
        byStart[start] ?? EnergyFlows()
    }
}
