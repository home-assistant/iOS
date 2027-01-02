import SwiftUI

/// A page of the server to go to: `ha-navigation-picker`. The dashboards, the views of the user's
/// own, the apps and the rest, or a path as it is typed.
struct DashboardNavigationField: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var configurations: [String: HADashboardValue] = [:]
    let request: DashboardSelectorRequest

    var body: some View {
        let words = context.strings.form.words
        HAPickerField(
            label: request.label,
            value: request.value?.stringValue,
            items: context.navigationPages.targets(configurations: configurations).map { target in
                HAPickerItem(
                    id: target.path,
                    primary: target.label,
                    secondary: target.path,
                    icon: target.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .linkIcon) }
                        ?? .linkIcon,
                    section: words.text("ui.components.navigation-picker.\(target.group.rawValue)")
                )
            },
            helper: request.helper,
            allowsCustomValue: true,
            isRequired: request.isRequired,
            isDisabled: request.isDisabled,
            onChange: { request.$value.wrappedValue = $0.map(HADashboardValue.string) }
        )
        .task {
            for path in context.navigationPages.dashboardPaths where configurations[path] == nil {
                configurations[path] = await context.loadDashboardConfiguration(path)
            }
        }
    }
}

#Preview {
    DashboardNavigationField(request: DashboardSelectorRequest(
        selector: .navigation(options: .object([:])),
        value: .constant("/lovelace/0"),
        label: "Navigation path"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
