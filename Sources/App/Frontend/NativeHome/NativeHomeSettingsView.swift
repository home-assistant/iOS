import Shared
import SwiftUI

/// Home Assistant's settings as the app draws them, with the app's own settings among them: the
/// app's side of the frontend's `ha-config-dashboard`.
///
/// The frontend lists the app it runs in as one row, "Companion app", which opens the app's
/// settings. Here they are one screen: Home Assistant's pages first, then a section for what is
/// the app's own (its servers, sensors, notifications, widgets and the rest), each leading to the
/// screen it always had. A page of Home Assistant's has no native version yet, which is said.
struct NativeHomeSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appSettingsPresenter) private var appSettings
    @EnvironmentObject private var viewControllerProvider: ViewControllerProvider
    @State private var path: [SettingsItem] = []
    /// The page of Home Assistant's that was asked for and has no native version yet.
    @State private var unavailablePage: String?
    @State private var showAbout = false
    @State private var whatsNewRelease: WhatsNewRelease?
    @StateObject private var recentAlerts = RecentServerAlertsObserver()

    private static let helpURL = URL(string: "https://companion.home-assistant.io")
    /// The disc of the rows that are about the app as a whole.
    private static let appColor = Color(hex: "#3B808E")
    private static let serversColor = Color(hex: "#301ABE")

    /// What is known of the server on screen: who is using it and what it runs.
    private var hass: HomeAssistantSnapshot? {
        (appSettings?.appCoordinator?.frontend as? NativeHomeFrontend)?.viewModel.context.hass
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.three) {
                    homeAssistantPages
                    companion
                }
                .padding(.vertical, DesignSystem.Spaces.two)
            }
            .background(Color.haSecondaryBackground.ignoresSafeArea())
            .navigationTitle(L10n.Settings.NavigationBar.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        dismiss()
                    }
                }
            }
            .navigationDestination(for: SettingsItem.self) { item in
                item.destinationView
            }
            // A page of Home Assistant's that has no native version yet is said, as anywhere else.
            .alert(
                L10n.NativeHome.Unsupported.title,
                isPresented: Binding(get: { unavailablePage != nil }, set: { if !$0 { unavailablePage = nil } }),
                presenting: unavailablePage
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { page in
                Text(L10n.NativeHome.Unsupported.feature(page))
            }
            .sheet(isPresented: $showAbout) {
                NavigationStack {
                    AboutView()
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                CloseButton {
                                    showAbout = false
                                }
                            }
                        }
                }
            }
            .sheet(item: $whatsNewRelease) { release in
                WhatsNewView(release: release) {
                    WhatsNewEngine().markSeen(release)
                }
            }
        }
        .task {
            await recentAlerts.refresh()
        }
    }

    // MARK: - Home Assistant's pages

    @ViewBuilder private var homeAssistantPages: some View {
        let groups = ConfigDashboardPage.groups(
            components: hass?.components ?? [],
            isAdmin: hass?.user?.isAdmin == true
        )
        ForEach(Array(groups.enumerated()), id: \.offset) { _, pages in
            HAConfigCard {
                HAConfigNavigationList(items: pages.map { page in
                    HAConfigNavigationItem(
                        id: page.rawValue,
                        title: page.title,
                        description: page.summary,
                        icon: page.icon,
                        iconColor: Color(hex: page.iconColorHex)
                    )
                }) { item in
                    unavailablePage = item.title
                }
            }
        }
    }

    // MARK: - The app's own

    @ViewBuilder private var companion: some View {
        HASectionTitle(L10n.NativeHome.Settings.Companion.title)
        // A recent alert puts Alerts above everything else, as in the app's own list.
        ForEach(SettingsSection.groupsAboveServers(hasRecentAlert: recentAlerts.hasRecentAlert), id: \.self) {
            card(for: $0)
        }
        HAConfigCard {
            HAConfigNavigationList(items: [item(.servers, color: Self.serversColor)]) { _ in
                path.append(.servers)
            }
        }
        ForEach(SettingsSection.groupsAboveTrailingRows, id: \.self) { card(for: $0) }
        HAConfigCard {
            HAConfigNavigationList(items: aboutItems) { item in
                if item.id == SettingsItem.whatsNew.rawValue {
                    whatsNewRelease = WhatsNewEngine().latestRelease()
                } else {
                    showAbout = true
                }
            }
        }
        ForEach(SettingsSection.groupsBelowTrailingRows(hasRecentAlert: recentAlerts.hasRecentAlert), id: \.self) {
            card(for: $0)
        }
    }

    /// One of the app's groups of settings as a card, under the group's name where it has one.
    @ViewBuilder
    private func card(for section: SettingsSection) -> some View {
        let items = section.items
        if !items.isEmpty {
            HAConfigCard(title: section.header) {
                HAConfigNavigationList(items: items.map { item($0, color: section.configColor) }) { selected in
                    guard let item = SettingsItem(rawValue: selected.id) else {
                        return
                    }
                    if item == .help {
                        // The app's documentation is a web site, and opens as one.
                        if let url = Self.helpURL {
                            openURLInBrowser(url, viewControllerProvider.viewController)
                        }
                    } else {
                        path.append(item)
                    }
                }
            }
        }
    }

    private func item(_ item: SettingsItem, color: Color) -> HAConfigNavigationItem {
        HAConfigNavigationItem(
            id: item.rawValue,
            title: item.title,
            description: item.subtitle,
            icon: item.materialIcon,
            iconColor: color
        )
    }

    /// What's new in the app, while there is something to tell, and what the app is.
    private var aboutItems: [HAConfigNavigationItem] {
        var items: [HAConfigNavigationItem] = []
        if WhatsNewEngine().latestRelease() != nil {
            items.append(item(.whatsNew, color: Self.appColor))
        }
        items.append(HAConfigNavigationItem(
            id: "about",
            title: L10n.NativeHome.Settings.Companion.about,
            icon: .informationOutlineIcon,
            iconColor: Self.appColor
        ))
        return items
    }
}

#Preview {
    NativeHomeSettingsView()
        .injectingViewControllerProvider()
}
