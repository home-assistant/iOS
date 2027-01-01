import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Who sees a view in the navigation (`hui-view-visibility-editor`): a switch for everybody who can
/// sign in.
struct DashboardConfigViewVisibilityEditor: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @Binding var value: HADashboardValue
    @State private var users: [ConfigUser]?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            Text(context.strings.form.words.text("edit_view.visibility.select_users"))
                .haTextStyle(.secondary)
            if let users {
                ForEach(users) { user in
                    HASwitchField(label: name(user), isOn: isVisible(to: user, of: users))
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        }
        .task {
            users = await editing.services.users().sorted {
                name($0).localizedStandardCompare(name($1)) == .orderedAscending
            }
        }
    }

    private func name(_ user: ConfigUser) -> String {
        user.name ?? user.username ?? user.id
    }

    private func isVisible(to user: ConfigUser, of users: [ConfigUser]) -> Binding<Bool> {
        Binding(
            get: { DashboardViewSettings.isVisible(value, to: user.id) },
            set: { isVisible in
                value = DashboardViewSettings.setting(
                    value,
                    isVisible: isVisible,
                    to: user.id,
                    users: users.map(\.id)
                )
            }
        )
    }
}

#Preview {
    DashboardConfigViewVisibilityEditor(value: .constant(DashboardEditorDemoFixtures.sectionsView))
        .padding()
        .dashboardConfigPreview([:])
}
