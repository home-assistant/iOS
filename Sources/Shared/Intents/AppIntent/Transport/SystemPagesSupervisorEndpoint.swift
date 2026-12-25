import Foundation

/// The parts of the Supervisor's API (`supervisor/api`) the system's pages reach, each by its
/// endpoint as the pages write it, `<name>` standing for an interface's or a mount's name: what
/// they read with `get`, and the few things they change with `post`.
///
/// These are the only endpoints ``SystemPagesAppIntent`` passes to the Supervisor.
public enum SystemPagesSupervisorEndpoint: String, CaseIterable, Sendable {
    case apps = "/addons"
    case hostInfo = "/host/info"
    case resolutionInfo = "/resolution/info"
    case coreStats = "/core/stats"
    case supervisorStats = "/supervisor/stats"
    case networkInfo = "/network/info"
    case accessPoints = "/network/interface/<name>/accesspoints"
    case operatingSystemInfo = "/os/info"
    case hardwareInfo = "/hardware/info"
    case mounts = "/mounts"
    case dataDisks = "/os/datadisk/list"
    /// The host reboots, or shuts down.
    case reboot = "/host/reboot"
    case shutdown = "/host/shutdown"
    /// An interface's addresses, name servers or Wi-Fi network change.
    case updateInterface = "/network/interface/<name>/update"
    /// The host is renamed.
    case hostOptions = "/host/options"
    case reloadMount = "/mounts/<name>/reload"
    /// The storage local backups are kept in changes.
    case mountOptions = "/mounts/options"
    /// The data moves to another disk, and the host reboots.
    case moveDataDisk = "/os/datadisk/move"

    /// What stands for a name in an endpoint.
    static let namePlaceholder = "<name>"
    /// What a message to the Supervisor may hold.
    static let messageFields: Set<String> = ["endpoint", "method", "data", "timeout"]

    /// The method the endpoint is reached with, as the frontend writes it.
    public var method: String {
        switch self {
        case .apps, .hostInfo, .resolutionInfo, .coreStats, .supervisorStats, .networkInfo, .accessPoints,
             .operatingSystemInfo, .hardwareInfo, .mounts, .dataDisks:
            "get"
        case .reboot, .shutdown, .updateInterface, .hostOptions, .reloadMount, .mountOptions, .moveDataDisk:
            "post"
        }
    }

    /// What the endpoint is sent as `data`: nothing for most, exactly these fields for a few, and
    /// `nil` for an interface's options, which are the form's.
    public var dataFields: Set<String>? {
        switch self {
        case .hostOptions: ["hostname"]
        case .mountOptions: ["default_backup_mount"]
        case .moveDataDisk: ["device"]
        case .updateInterface: nil
        case .apps, .hostInfo, .resolutionInfo, .coreStats, .supervisorStats, .networkInfo, .accessPoints,
             .operatingSystemInfo, .hardwareInfo, .mounts, .dataDisks, .reboot, .shutdown, .reloadMount:
            []
        }
    }

    /// The endpoint a path is, a name standing where the endpoint has one.
    public init?(path: String) {
        let components = path.split(separator: "/", omittingEmptySubsequences: false)
        let match = Self.allCases.first { endpoint in
            let pattern = endpoint.rawValue.split(separator: "/", omittingEmptySubsequences: false)
            return pattern.count == components.count && zip(pattern, components).allSatisfy { expected, component in
                expected == Self.namePlaceholder ? Self.isName(component) : expected == component
            }
        }
        guard let match else {
            return nil
        }
        self = match
    }

    /// Whether a message to the Supervisor is one the pages send: an endpoint of these, with its
    /// own method, nothing beside what a message holds, and as data what that endpoint takes.
    public static func allows(fields: [String: Any]) -> Bool {
        guard Set(fields.keys).isSubset(of: messageFields),
              let endpoint = (fields["endpoint"] as? String).flatMap(SystemPagesSupervisorEndpoint.init(path:)),
              (fields["method"] as? String) == endpoint.method else {
            return false
        }
        guard let dataFields = endpoint.dataFields else {
            return fields["data"] is [String: Any]
        }
        if dataFields.isEmpty {
            return fields["data"] == nil
        }
        return (fields["data"] as? [String: Any]).map { Set($0.keys) == dataFields } == true
    }

    /// An interface's or a mount's name: letters, digits, `_`, `-` and `.` (`end0.100`), and not
    /// a step out of its place in the path.
    private static func isName(_ name: Substring) -> Bool {
        !name.isEmpty && name != "." && name != ".." && name.allSatisfy {
            $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" || $0 == ".")
        }
    }
}
