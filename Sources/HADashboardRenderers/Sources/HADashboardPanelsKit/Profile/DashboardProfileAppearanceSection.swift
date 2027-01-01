import HADashboardUIKit
import SwiftUI

/// The dashboard the user starts on, their sidebar and, for administrators, the pickers' entity ids
/// (`ha-profile-section-preferences`), saved with their account.
struct DashboardProfileAppearanceSection<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var model: DashboardProfileModel<Host>
    let user: ProfileUser
    @State private var isEditingSidebar = false

    var body: some View {
        let core = model.userData[.core]
        Section {
            DashboardProfileChoiceRow(
                title: strings.profileDashboard,
                description: strings.profileDashboardDescription,
                options: dashboardOptions(selection: core?["default_panel"]?.stringValue),
                selection: core?["default_panel"]?.stringValue ?? Self.systemDashboard,
                onSelect: { save(.defaultPanel($0 == Self.systemDashboard ? nil : $0)) }
            )
            HStack {
                Text(strings.profileCustomizeSidebar)
                Spacer(minLength: DesignSystem.Spaces.one)
                Button(strings.profileEdit) {
                    // A host that answers the sidebar's requests gets the native editor.
                    if DashboardProfileSheets.isAvailable(on: model.host) {
                        isEditingSidebar = true
                    } else {
                        model.host.presentUnavailable(strings.profileCustomizeSidebar)
                    }
                }
                .buttonStyle(.haBorderless)
                .sheet(isPresented: $isEditingSidebar) {
                    DashboardProfileSheets.sidebarEditor(on: model.host)
                }
            }
            if user.isAdmin {
                Toggle(isOn: Binding(
                    get: { core?["showEntityIdPicker"]?.boolValue ?? false },
                    set: { save(.showEntityIdPicker($0)) }
                )) {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        Text(strings.profileEntityIdPicker)
                        Text(strings.profileEntityIdPickerDescription)
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                }
            }
        } header: {
            Text(strings.profileUserPreferencesDetail)
                .haFont(.subheadline)
                .textCase(nil)
        }
    }

    private func save(_ change: ProfileUserDataChange) {
        model.save(change, failureTitle: strings.errorLabel)
    }

    /// The system's choice, the server's own dashboards, then the user's; the one saved is offered
    /// too when it is none of them.
    private func dashboardOptions(selection: String?) -> [DashboardProfileOption] {
        let choices = ProfileDashboardChoice.builtIn(panels: model.panels)
            + ProfileDashboardChoice.userDashboards(model.dashboards, isAdmin: user.isAdmin)
        var options = [DashboardProfileOption(id: Self.systemDashboard, title: strings.profileDashboardSystem)]
        options += choices.map { choice in
            let title = switch choice.kind {
            case let .builtIn(dashboard): title(of: dashboard)
            case let .user(title): title
            }
            return DashboardProfileOption(id: choice.urlPath, title: title)
        }
        if let selection, !options.contains(where: { $0.id == selection }) {
            let title = selection == ProfileDashboardChoice.lovelace ? strings.profileDashboardLovelace : selection
            options.append(DashboardProfileOption(id: selection, title: title))
        }
        return options
    }

    private func title(of dashboard: ProfileBuiltInDashboard) -> String {
        switch dashboard {
        case .home: strings.profileDashboardHome
        case .light: strings.profileDashboardLight
        case .security: strings.profileDashboardSecurity
        case .climate: strings.profileDashboardClimate
        case .energy: strings.profileDashboardEnergy
        case .maintenance: strings.profileDashboardMaintenance
        }
    }

    /// The value saved for "Auto (use system settings)": none at all.
    private static var systemDashboard: String {
        ""
    }
}

#Preview {
    let model = DashboardProfileModel(host: DashboardPanelsPreviewHost())
    NavigationStack {
        List {
            DashboardProfileAppearanceSection(
                model: model,
                user: ProfileUser(id: "preview", name: "Alex Johnson", isOwner: true, isAdmin: true)
            )
        }
        .task {
            await model.loadPreferences()
        }
    }
}
