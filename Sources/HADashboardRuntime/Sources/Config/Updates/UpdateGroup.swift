import Foundation

/// A card of the updates page: the updates of Home Assistant itself, of an integration, or of
/// the apps.
public struct UpdateGroup: Identifiable, Equatable, Sendable {
    public var id: String {
        switch kind {
        case .system: "system"
        case .apps: "apps"
        case let .integration(domain): "integration.\(domain)"
        }
    }

    public let kind: UpdateGroupKind
    /// The integration's name, for an integration's group.
    public let title: String?
    public let rows: [UpdateRow]

    /// Whether it has a button to install all of its updates: every group but Home Assistant's,
    /// whose updates are installed one at a time.
    public var showsUpdateAll: Bool {
        kind != .system
    }

    /// Whether every update in it is being installed, which disables its button.
    public var isInstallingAll: Bool {
        rows.allSatisfy(\.isInstalling)
    }

    public init(kind: UpdateGroupKind, title: String? = nil, rows: [UpdateRow]) {
        self.kind = kind
        self.title = title
        self.rows = rows
    }
}
