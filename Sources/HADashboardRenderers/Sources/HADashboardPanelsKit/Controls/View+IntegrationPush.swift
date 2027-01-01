import HADashboardUIKit
import SwiftUI

public extension View {
    /// Pushes the page at an address of the server while `path` is set, for a button that leads
    /// somewhere as a link of the frontend does. The host decides where an address goes
    /// (``SwiftUICore/EnvironmentValues/dashboardConfigDestination``); for one it draws nothing
    /// for, `onUnavailable` is told and nothing is pushed.
    func integrationPush(_ path: Binding<String?>, onUnavailable: @escaping (String) -> Void) -> some View {
        modifier(IntegrationPushModifier(path: path, onUnavailable: onUnavailable))
    }
}

private struct IntegrationPushModifier: ViewModifier {
    @Environment(\.dashboardConfigDestination) private var destination
    @Binding var path: String?
    let onUnavailable: (String) -> Void

    func body(content: Content) -> some View {
        content
            .onChange(of: path) { asked in
                if let asked, destination(asked) == nil {
                    path = nil
                    onUnavailable(asked)
                }
            }
            .navigationDestination(isPresented: Binding(
                get: { path.map { destination($0) != nil } ?? false },
                set: {
                    if !$0 {
                        path = nil
                    }
                }
            )) {
                if let path {
                    destination(path)
                }
            }
    }
}
