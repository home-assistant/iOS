import Shared
import SwiftUI

struct ServerAlertsView: View {
    @StateObject private var viewModel: ServerAlertsViewModel

    /// The view model is injectable so tests and previews can supply their own alerts.
    init(viewModel: ServerAlertsViewModel? = nil) {
        self._viewModel = StateObject(wrappedValue: viewModel ?? ServerAlertsViewModel())
    }

    var body: some View {
        List {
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
                } else if viewModel.alerts.isEmpty {
                    Text(L10n.Settings.Alerts.empty)
                        .font(.callout)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(viewModel.alerts, id: \.id) { alert in
                        Button {
                            viewModel.open(alert)
                        } label: {
                            HStack(spacing: DesignSystem.Spaces.two) {
                                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                                    Text(alert.message)
                                        .foregroundColor(.primary)
                                    Text(alert.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.footnote)
                                        .foregroundColor(.secondary)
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
