import Shared
import SwiftUI

struct ServerAlertsView: View {
    @StateObject private var viewModel: ServerAlertsViewModel

    /// The view model is injectable so tests and previews can supply their own alerts.
    init(viewModel: ServerAlertsViewModel? = nil) {
        self._viewModel = StateObject(wrappedValue: viewModel ?? ServerAlertsViewModel())
    }

    var body: some View {
        SettingsList {
            AppleLikeListTopRowHeader(
                image: .alertOutlineIcon,
                title: L10n.Settings.Alerts.title,
                subtitle: L10n.Settings.Alerts.body
            )

            Section {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else if viewModel.failedToLoad {
                    Text(L10n.Settings.Alerts.error)
                        .font(.callout)
                        .foregroundColor(.secondary)
                } else if viewModel.items.isEmpty {
                    Text(L10n.Settings.Alerts.empty)
                        .font(.callout)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(viewModel.items) { item in
                        Button {
                            viewModel.open(item.alert)
                        } label: {
                            HStack(spacing: DesignSystem.Spaces.two) {
                                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                                    Text(item.alert.message)
                                        .foregroundColor(.primary)
                                    Text(item.alert.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
                                    if !item.affectedServerNames.isEmpty {
                                        FlowLayout {
                                            // By position: two servers can share a name.
                                            ForEach(
                                                Array(item.affectedServerNames.enumerated()),
                                                id: \.offset
                                            ) { _, name in
                                                // The row is the button: the badge only names the server.
                                                HABadge(icon: .serverIcon) {
                                                    Text(name)
                                                        .foregroundStyle(Color.primary)
                                                }
                                                .accessibilityIdentifier(
                                                    AccessibilityIdentifier.alertsServerBadge.rawValue
                                                )
                                            }
                                        }
                                        .padding(.top, DesignSystem.Spaces.half)
                                    }
                                }
                                Spacer()
                                MaterialDesignIconsImage(icon: .openInNewIcon, size: 18)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .listTopContentMargin()
        .task {
            await viewModel.load()
        }
    }
}

extension ServerAlertsView: SettingsScreenSearchable {
    static var settingsSearchEntries: [SettingsSearchEntry] {
        [SettingsSearchEntry(L10n.Settings.Alerts.title)]
    }
}

#Preview {
    NavigationView {
        ServerAlertsView()
    }
}
