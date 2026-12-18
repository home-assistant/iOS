import Foundation

/// The series of the "Individual devices detail" chart, worked out as the frontend's
/// `generateEnergyDevicesDetailGraphData` does.
///
/// A device that others are part of (`included_in_stat`) only shows what they do not account for,
/// and is called "… (untracked)". Devices are ordered by that over the stretch, largest first.
/// When the home's use is known (a grid, solar, battery or home meter), what the devices do not
/// account for is a last "Untracked consumption" series, and what they report beyond it an
/// "Over-reported consumption" one.
public struct EnergyDevicesDetail: Equatable, Sendable {
    /// The devices, largest first, at most `maxDevices`.
    public let devices: [EnergyDeviceSeries]
    /// What the devices leave of the home's use, in every part; `nil` when the home's use is not
    /// known.
    public let untracked: EnergyDeviceSeries?
    /// Where the devices report more than the home used, as negative bars; `nil` when they never
    /// do.
    public let overReported: EnergyDeviceSeries?
    /// The same for the compared stretch, in the same order; empty without one.
    public let compareDevices: [EnergyDeviceSeries]
    public let compareUntracked: EnergyDeviceSeries?
    public let compareOverReported: EnergyDeviceSeries?

    public init(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        compareChanges: EnergyChanges? = nil,
        maxDevices: Int? = nil
    ) {
        let devices = preferences.devices
        var children: [String: [String]] = [:]
        for device in devices {
            if let parent = device.includedIn {
                children[parent, default: []].append(device.statistic)
            }
        }
        let growth = Dictionary(
            devices.map { ($0.statistic, changes.growth($0.statistic) ?? 0) },
            uniquingKeysWith: { first, _ in first }
        )
        let exChildren = devices.map { device in
            (children[device.statistic] ?? []).reduce(growth[device.statistic] ?? 0) { $0 - (growth[$1] ?? 0) }
        }
        let order = devices.indices.sorted { lhs, rhs in
            exChildren[lhs] != exChildren[rhs] ? exChildren[lhs] > exChildren[rhs] : lhs < rhs
        }
        // No limit, or 0, shows them all.
        let shown = Array(order.prefix(maxDevices.flatMap { $0 > 0 ? $0 : nil } ?? order.count))

        let mainSum = EnergySumData(preferences: preferences, changes: changes)
        let showsUntracked = [.fromGrid, .solar, .fromBattery, .home].contains { mainSum.series[$0] != nil }

        func process(_ changes: EnergyChanges) -> (EnergyDeviceSeries?, EnergyDeviceSeries?, [EnergyDeviceSeries]) {
            let series = shown.map { index in
                let device = devices[index]
                return EnergyDeviceSeries(
                    statistic: device.statistic,
                    label: children[device.statistic] != nil ? .suffixed(device.label, .untracked) : device.label,
                    paletteIndex: index,
                    points: Self.points(device.statistic, children: children[device.statistic] ?? [], changes: changes)
                )
            }
            guard showsUntracked else {
                return (nil, nil, series)
            }
            let consumption = EnergyConsumption(EnergySumData(preferences: preferences, changes: changes))
            var tracked: [Date: Double] = [:]
            for point in series.flatMap(\.points) {
                tracked[point.start, default: 0] += point.value
            }
            var positive: [EnergyChartPoint] = []
            var negative: [EnergyChartPoint] = []
            for start in consumption.byStart.keys.sorted() {
                let raw = consumption[start].usedTotal - (tracked[start] ?? 0)
                positive.append(EnergyChartPoint(start: start, value: max(0, raw)))
                if raw < 0 {
                    negative.append(EnergyChartPoint(start: start, value: raw))
                }
            }
            return (
                EnergyDeviceSeries(
                    statistic: nil,
                    label: .phrase(.untrackedConsumption),
                    paletteIndex: nil,
                    points: positive
                ),
                negative.isEmpty ? nil : EnergyDeviceSeries(
                    statistic: nil,
                    label: .phrase(.overReportedConsumption),
                    paletteIndex: nil,
                    points: negative
                ),
                series
            )
        }

        (self.untracked, self.overReported, self.devices) = process(changes)
        if let compareChanges {
            (self.compareUntracked, self.compareOverReported, self.compareDevices) = process(compareChanges)
        } else {
            (self.compareUntracked, self.compareOverReported, self.compareDevices) = (nil, nil, [])
        }
    }

    /// A device's bars: each change, less what the devices that are part of it used in the same
    /// part, never below 0. Changes of 0 and repeated starts are skipped.
    static func points(_ statistic: String, children: [String], changes: EnergyChanges) -> [EnergyChartPoint] {
        let childValues = children.map { child in
            var values: [Date: Double] = [:]
            for change in changes.byStatistic[child] ?? [] where values[change.start] == nil {
                values[change.start] = change.value
            }
            return values
        }
        var points: [EnergyChartPoint] = []
        var previous: Date?
        for change in changes.byStatistic[statistic] ?? [] where change.value != 0 && change.start != previous {
            let fromChildren = childValues.reduce(0) { $0 + ($1[change.start] ?? 0) }
            points.append(EnergyChartPoint(start: change.start, value: max(change.value - fromChildren, 0)))
            previous = change.start
        }
        return points
    }
}
