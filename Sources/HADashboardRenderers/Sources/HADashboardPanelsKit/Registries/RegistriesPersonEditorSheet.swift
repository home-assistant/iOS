import HADashboardUIKit
import SwiftUI

/// The editor of a new person in a sheet, for "Add person" outside the people's own page.
public struct RegistriesPersonEditorSheet<Host: DashboardRegistriesHost>: View {
    @ObservedObject private var host: Host
    private let onDone: () -> Void

    /// - Parameter onDone: The server made the person.
    public init(host: Host, onDone: @escaping () -> Void = {}) {
        self.host = host
        self.onDone = onDone
    }

    public var body: some View {
        NavigationStack {
            RegistriesPersonEditorPage(host: host, person: nil, onDone: onDone)
        }
        .modifier(host.surroundings())
    }
}

#Preview {
    RegistriesPersonEditorSheet(host: DashboardRegistriesPreviewHost())
        .environmentObject(DashboardConfigPreviewFixtures.context)
}
