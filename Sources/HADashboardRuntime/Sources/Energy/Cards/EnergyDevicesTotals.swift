import Foundation

/// The bars or slices of the "Individual devices" chart, worked out as its card does: each
/// device's use over the stretch, less what the devices that are part of it used (or, with
/// `hidesCompoundStatistics`, without the devices others are part of), largest first.
public struct EnergyDevicesTotals: Equatable, Sendable {
    /// Largest first, at most `maxDevices`; in the pie, the untracked slice sorts among them.
    public let entries: [EnergyDeviceTotal]

    public init(entries: [EnergyDeviceTotal]) {
        self.entries = entries
    }

    /// - Parameters:
    ///   - includesUntracked: Adds an "Untracked consumption" slice for what the devices leave of
    ///     the home's use, when that is known and more than 0, as the pie does; the bars do not.
    public init(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges,
        compareChanges: EnergyChanges? = nil,
        includesUntracked: Bool = false,
        hidesCompoundStatistics: Bool = false,
        maxDevices: Int? = nil
    ) {
        let devices = preferences.devices
        let parents = Set(devices.compactMap(\.includedIn))
        func totals(_ changes: EnergyChanges) -> [String: Double] {
            Dictionary(
                devices.map { ($0.statistic, changes.growth($0.statistic) ?? 0) },
                uniquingKeysWith: { a, _ in a }
            )
        }
        func netValue(_ device: EnergyDashboardPreferences.Device, _ totals: [String: Double]) -> Double {
            let total = totals[device.statistic] ?? 0
            let fromChildren = devices.filter { $0.includedIn == device.statistic }
                .reduce(0) { $0 + (totals[$1.statistic] ?? 0) }
            return total - min(total, fromChildren)
        }
        let current = totals(changes)
        let compare = compareChanges.map(totals)

        var entries: [EnergyDeviceTotal] = []
        for (index, device) in devices.enumerated() {
            let isParent = parents.contains(device.statistic)
            var value = current[device.statistic] ?? 0
            var compareValue = compare.map { $0[device.statistic] ?? 0 }
            if !hidesCompoundStatistics {
                value = netValue(device, current)
            } else if isParent {
                continue
            }
            if let compare {
                compareValue = netValue(device, compare)
            }
            entries.append(EnergyDeviceTotal(
                statistic: device.statistic,
                label: isParent ? .suffixed(device.label, .untracked) : device.label,
                paletteIndex: index,
                value: value,
                compareValue: compareValue
            ))
        }

        if includesUntracked {
            let sum = EnergySumData(preferences: preferences, changes: changes)
            let showsUntracked = [.fromGrid, .solar, .fromBattery, .home].contains { sum.series[$0] != nil }
            let untracked = showsUntracked
                ? EnergyConsumption(sum).total.usedTotal - entries.reduce(0) { $0 + $1.value } : 0
            if untracked > 0 {
                let compareUntracked = compareChanges.map { changes in
                    EnergyConsumption(EnergySumData(preferences: preferences, changes: changes)).total.usedTotal
                        - entries.reduce(0) { $0 + ($1.compareValue ?? 0) }
                }
                entries.append(EnergyDeviceTotal(
                    statistic: nil,
                    label: .phrase(.untrackedConsumption),
                    paletteIndex: nil,
                    value: untracked,
                    compareValue: compareUntracked.flatMap { $0 > 0 ? $0 : nil }
                ))
            }
        }

        let sorted = entries.enumerated().sorted { lhs, rhs in
            lhs.element.value != rhs.element.value ? lhs.element.value > rhs.element.value : lhs.offset < rhs.offset
        }.map(\.element)
        self.init(entries: Array(sorted.prefix(maxDevices.flatMap { $0 > 0 ? $0 : nil } ?? sorted.count)))
    }

    /// The pie's centre: everything shown, less the entries the user hid.
    public func total(hiding hidden: Set<String> = []) -> Double {
        entries.filter { !hidden.contains($0.statistic ?? "untracked") }.reduce(0) { $0 + $1.value }
    }
}
