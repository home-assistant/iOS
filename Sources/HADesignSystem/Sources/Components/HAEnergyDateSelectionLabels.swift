#if !os(watchOS)
import Foundation

/// The words of an ``HAEnergyDateSelection``, already localized: the frontend's
/// `energy_period_selector.*` strings, "Select time period" and the overflow menu's name.
public struct HAEnergyDateSelectionLabels: Equatable, Sendable {
    public var selectPeriod: String
    public var now: String
    public var previous: String
    public var next: String
    public var moreOptions: String
    public var compare: String
    public var combineSources: String
    public var downloadData: String

    public init(
        selectPeriod: String,
        now: String,
        previous: String,
        next: String,
        moreOptions: String,
        compare: String,
        combineSources: String,
        downloadData: String
    ) {
        self.selectPeriod = selectPeriod
        self.now = now
        self.previous = previous
        self.next = next
        self.moreOptions = moreOptions
        self.compare = compare
        self.combineSources = combineSources
        self.downloadData = downloadData
    }
}

extension HAEnergyDateSelectionLabels: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-period-selector" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
