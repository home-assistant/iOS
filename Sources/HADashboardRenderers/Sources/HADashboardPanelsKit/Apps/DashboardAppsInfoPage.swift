import HADashboardUIKit
import SwiftUI

/// What the Apps settings say on a server without the Supervisor (`ha-config-apps-info`): what an
/// app is, why there are none here, and the way not to be told again.
public struct DashboardAppsInfoPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    private let host: Host
    @State private var isDismissing = false
    @State private var error: String?

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        IntegrationPageScroll {
            HACard {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        MaterialDesignIconsImage(icon: .puzzleIcon, size: 40)
                            .foregroundStyle(Color.haPrimary)
                            .accessibilityHidden(true)
                        Text(strings.infoWhatIsAnApp)
                            .haFont(.title3.weight(.medium))
                            .accessibilityAddTraits(.isHeader)
                    }
                    Text(strings.infoWhatIsAnAppDescription)
                        .haFont(.subheadline)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(DesignSystem.Spaces.two)
            }
            HACard {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    Text(strings.infoWhyNotAvailable)
                        .haFont(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text(strings.infoInstallationHint)
                        .haFont(.subheadline)
                    HStack {
                        if let url = Self.documentationURL {
                            Button(strings.infoLearnMore) {
                                openURL(url)
                            }
                            .buttonStyle(.haCompact(.brand, appearance: .plain))
                        }
                        Spacer(minLength: DesignSystem.Spaces.one)
                        Button(strings.infoDismiss) {
                            Task {
                                await dismissForGood()
                            }
                        }
                        .buttonStyle(.haCompact(.danger))
                        .disabled(isDismissing)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(DesignSystem.Spaces.two)
            }
        }
        .navigationTitle(strings.caption)
        .navigationBarTitleDisplayMode(.inline)
        .integrationError($error)
    }

    static var documentationURL: URL? {
        URL(string: "https://www.home-assistant.io/apps/")
    }

    /// `_dismiss`: remembered with the user's other choices, then back to the settings.
    private func dismissForGood() async {
        isDismissing = true
        defer {
            isDismissing = false
        }
        switch await AppsInfoDismissal.save(host: host) {
        case .success:
            dismiss()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppsInfoPage(host: host)
    }
    .environmentObject(host.context)
}
