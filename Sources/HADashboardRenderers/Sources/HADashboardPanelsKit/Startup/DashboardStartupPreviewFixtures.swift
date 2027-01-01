import Foundation
import HADashboardUIKit

/// What ``DashboardPanelsPreviewHost`` says of a server's startup, at a few of its moments: the
/// messages of `subscribe_bootstrap_progress` as a server sends them, and its answer to
/// `integration/setup_info`.
public enum DashboardStartupPreviewFixtures {
    /// Before the integrations are counted.
    public static let preparing: HADashboardValue = [
        "phase": "preparing",
        "elapsed": 0,
        "integrations": ["total": .null, "done": 0, "failed": []],
        "active": [:],
    ]

    /// A quarter of the integrations set up, three of them being set up.
    public static let settingUp: HADashboardValue = [
        "phase": "setup",
        "elapsed": 12.4,
        "integrations": ["total": 40, "done": 10, "failed": []],
        "active": ["hue": 2.1, "esphome": 8.5, "met": 0.4],
    ]

    /// Every integration done but two that take long, one having failed.
    public static let wrappingUp: HADashboardValue = [
        "phase": "wrap_up",
        "elapsed": 31.2,
        "integrations": ["total": 40, "done": 38, "failed": ["shelly"]],
        "active": ["esphome": 27.3, "zha": 19.8],
    ]

    /// Started, everything set up.
    public static let started: HADashboardValue = [
        "phase": "running",
        "elapsed": 34.6,
        "integrations": ["total": 40, "done": 40, "failed": []],
        "active": [:],
    ]

    /// Started, two integrations having failed.
    public static let startedWithFailures: HADashboardValue = [
        "phase": "running",
        "elapsed": 34.6,
        "integrations": ["total": 40, "done": 40, "failed": ["shelly", "cast"]],
        "active": [:],
    ]

    /// `integration/setup_info`: more integrations than the details list, one without a time.
    public static let integrationSetups: HADashboardValue = [
        ["domain": "esphome", "seconds": 28.94],
        ["domain": "zha", "seconds": 21.37],
        ["domain": "hue", "seconds": 4.52],
        ["domain": "met", "seconds": 1.86],
        ["domain": "google_translate", "seconds": 1.24],
        ["domain": "ipp", "seconds": 0.93],
        ["domain": "template", "seconds": 0.61],
        ["domain": "timer", "seconds": 0.34],
        ["domain": "counter", "seconds": 0.31],
        ["domain": "input_boolean", "seconds": 0.27],
        ["domain": "input_number", "seconds": 0.22],
        ["domain": "script", "seconds": 0.08],
        ["domain": "automation"],
    ]
}
