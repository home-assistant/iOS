import SwiftUI

/// Where a row that leads to a page of the server's settings goes, by the page's address on the
/// server (`/config/logs`, `/config/devices/device/abc`). The host knows which pages it draws:
/// those it hands back are pushed where the row is, a settings page's stack or an entity's
/// details; for any other, whoever asked says the page has no native version yet.
public struct DashboardConfigDestination {
    private let destination: @MainActor (String) -> AnyView?

    public init(_ destination: @escaping @MainActor (_ path: String) -> AnyView?) {
        self.destination = destination
    }

    /// The page at an address, when the host draws it.
    @MainActor
    public func callAsFunction(_ path: String) -> AnyView? {
        destination(path)
    }

    /// No page anywhere: what previews and tests are given.
    public static let none = DashboardConfigDestination { _ in nil }
}
