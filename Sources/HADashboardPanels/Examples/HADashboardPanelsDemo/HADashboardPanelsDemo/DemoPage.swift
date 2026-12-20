import SFSafeSymbols

/// The pages the demo opens, in the order the root list shows them.
enum DemoPage: String, CaseIterable, Identifiable {
    case calendar
    case todo
    case energy
    case history
    case logbook
    case map
    case updates
    case repairs
    case discoveredDevices = "discovered_devices"
    case media
    case profile

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .calendar: "Calendar"
        case .todo: "To-do lists"
        case .energy: "Energy"
        case .history: "History"
        case .logbook: "Activity"
        case .map: "Map"
        case .updates: "Updates"
        case .repairs: "Repairs"
        case .discoveredDevices: "Discovered devices"
        case .media: "Media"
        case .profile: "Profile"
        }
    }

    var symbol: SFSymbol {
        switch self {
        case .calendar: .calendar
        case .todo: .checklist
        case .energy: .boltFill
        case .history: .chartXyaxisLine
        case .logbook: .listBullet
        case .map: .map
        case .updates: .arrowTriangle2Circlepath
        case .repairs: .wrenchAndScrewdriver
        case .discoveredDevices: .antennaRadiowavesLeftAndRight
        case .media: .playRectangle
        case .profile: .personCropCircle
        }
    }

    /// Whether the page brings its own navigation stack, as the app's tabs do, rather than being
    /// pushed onto one, as the settings pages are.
    var hasOwnNavigation: Bool {
        switch self {
        case .calendar, .todo, .energy, .history, .logbook, .map, .media, .profile: true
        case .updates, .repairs, .discoveredDevices: false
        }
    }
}
