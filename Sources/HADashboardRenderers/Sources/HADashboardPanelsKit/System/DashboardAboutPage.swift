import HADashboardUIKit
import SwiftUI

/// The about page of Home Assistant's settings (`ha-config-info`), drawn the way the app's settings
/// are: how Home Assistant was installed, the versions of what runs the server and of this app, the
/// Open Home Foundation, and the links to the website's pages about Home Assistant.
public struct DashboardAboutPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let appVersion: String?
    @State private var versions = AboutVersions()

    private enum Constants {
        static var logoSize: CGFloat {
            56
        }

        static var iconSize: CGFloat {
            24
        }

        static var foundationURL: URL {
            URL(string: "https://www.openhomefoundation.org")!
        }
    }

    /// - Parameter appVersion: the version of the app the page is shown in, which the frontend
    ///   shows as the companion app's.
    public init(host: Host, appVersion: String? = nil) {
        self.host = host
        self.appVersion = appVersion
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    /// The host, when it also answers what the system's pages ask, which the installation method is.
    private var pagesHost: (any DashboardSystemPagesHost)? {
        host as? any DashboardSystemPagesHost
    }

    public var body: some View {
        HAInsetList {
            Section {
                VStack(spacing: 8) {
                    MaterialDesignIconsImage(icon: .homeAssistantIcon, size: Constants.logoSize)
                        .foregroundStyle(Color(red: 0.094, green: 0.737, blue: 0.949))
                    Text(verbatim: "Home Assistant")
                        .haFont(.title2.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            Section {
                if pagesHost != nil {
                    version(strings.aboutInstallationMethod, versions.installationMethod)
                }
                version("Core", versions.core)
                if let supervisor = versions.supervisor {
                    version("Supervisor", supervisor)
                }
                if let operatingSystem = versions.operatingSystem {
                    version("Operating System", operatingSystem)
                }
                if let appVersion {
                    version(strings.aboutCompanionApp, appVersion)
                }
            }
            Section {
                Link(destination: Constants.foundationURL) {
                    linkLabel("\(strings.aboutProudPartOf) Open Home Foundation", icon: nil)
                }
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(strings.aboutDevelopedBy)
                    Text(strings.aboutLicense)
                }
            }
            Section {
                ForEach(AboutLink.allCases, id: \.self) { link in
                    Link(destination: link.url) {
                        linkLabel(title(of: link), icon: link.icon)
                    }
                }
            }
        }
        .navigationTitle(strings.aboutTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
        .task {
            await loadInstallationMethod()
        }
    }

    private func version(_ title: String, _ value: String?) -> some View {
        LabeledContent(title, value: value ?? "…")
            .textSelection(.enabled)
    }

    private func linkLabel(_ title: String, icon: MaterialDesignIcons?) -> some View {
        HStack {
            Label {
                Text(title)
                    .haTextStyle(.primary)
            } icon: {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: Constants.iconSize)
                }
            }
            Spacer(minLength: 8)
            Image(systemSymbol: .arrowUpRight)
                .font(.footnote.weight(.semibold))
                .haTextStyle(.tertiary)
        }
    }

    private func title(of link: AboutLink) -> String {
        switch link {
        case .changeLog: strings.aboutChangeLog
        case .thanks: strings.aboutThanks
        case .merch: strings.aboutMerch
        case .feature: strings.aboutFeature
        case .bug: strings.aboutBug
        case .help: strings.aboutHelp
        case .license: strings.aboutLicenseLink
        }
    }

    /// `subscribeSystemHealthInfo`: Home Assistant's own part is in its first message.
    private func loadInstallationMethod() async {
        guard let pagesHost else {
            return
        }
        var health = SystemHealthInfo()
        for await event in pagesHost.systemPagesEvents(.systemHealth) {
            let finished = health.apply(event)
            if case let .text(method) = health.domains[SystemHealthInfo.homeAssistant]?.info["installation_type"] {
                versions.installationMethod = method
                break
            }
            if finished {
                break
            }
        }
    }

    private func load() async {
        if case let .success(value) = await host.system(.coreConfiguration) {
            versions.core = value["version"]?.stringValue
            guard CoreConfiguration(value: value).components.contains("hassio") else {
                return
            }
        }
        if case let .success(value) = await host.system(.supervisor(.info)) {
            versions.supervisor = value["supervisor"]?.stringValue
        }
        if case let .success(value) = await host.system(.supervisor(.operatingSystem)) {
            versions.operatingSystem = value["version"]?.stringValue
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAboutPage(host: DashboardPanelsPreviewHost(), appVersion: "2026.12 (1)")
    }
}
