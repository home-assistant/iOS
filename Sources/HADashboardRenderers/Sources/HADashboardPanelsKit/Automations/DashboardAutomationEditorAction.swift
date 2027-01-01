import HADashboardUIKit

/// Opens the editor of an automation, a script or a scene where the host shows it, over the whole
/// screen, instead of pushing it on the stack of the page that leads to it. That stack can be in a
/// sheet, which leaves the editor less room than it could have.
public struct DashboardAutomationEditorAction {
    private let open: @MainActor (AutomationsRoute, HADashboardValue?) -> Void

    /// - Parameter open: shows an editor, given what a new automation, script or scene starts with
    ///   when it is made from another: what no address says.
    public init(_ open: @escaping @MainActor (_ route: AutomationsRoute, _ initialConfig: HADashboardValue?) -> Void) {
        self.open = open
    }

    @MainActor
    public func callAsFunction(_ route: AutomationsRoute, initialConfig: HADashboardValue? = nil) {
        open(route, initialConfig)
    }
}
