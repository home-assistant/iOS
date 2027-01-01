import HADashboardUIKit
import SwiftUI

/// The categories of one of the automations, scenes, scripts or helpers pages, each with its
/// icon, as the page's filter lists them ("Manage categories"). A host that also answers the
/// registries' requests (``DashboardRegistriesHost``) gets the page that makes and changes them.
public struct DashboardCategoriesPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    private let scope: ConfigCategoryScope

    public init(host: Host, scope: ConfigCategoryScope) {
        self.host = host
        self.scope = scope
    }

    public var body: some View {
        if let host = host as? any DashboardRegistriesHost {
            Self.editor(host, scope: scope)
        } else {
            list
        }
    }

    private static func editor(_ host: some DashboardRegistriesHost, scope: ConfigCategoryScope) -> AnyView {
        AnyView(RegistriesCategoriesPage(host: host, scope: scope))
    }

    private var list: some View {
        DashboardConfigListPage(
            host: host,
            title: strings.config.categoriesTitle,
            request: .categories(scope: scope),
            read: ConfigCategory.list(from:)
        ) { categories in
            Section {
                if categories.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.categoriesNone)
                }
                ForEach(categories) { category in
                    DashboardConfigRow(title: category.name) {
                        DashboardConfigIcon(named: category.icon, fallback: .tagIcon)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCategoriesPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            scope: .automation
        )
    }
}
