import HADashboardUIKit
import SwiftUI

/// The banner over the home dashboard that tells of the new overview (`ha-panel-home`'s
/// `.banner`): the Home Assistant mark, a line of welcome and "Learn more", which opens the notice
/// (``DashboardNewOverviewSheet``). Once the notice was closed, that it was read is saved under
/// `home` for everyone and the banner goes for good. It draws nothing for a server that was set
/// up with the new overview, one that kept its old overview, or one where the notice was read.
public struct DashboardNewOverviewBanner<Host: DashboardHomeEditingHost>: View {
    @Environment(\.homeEditingStrings) private var strings
    @ObservedObject private var host: Host
    @State private var home: HADashboardValue?
    @State private var onboardedVersion: String?
    @State private var panels: HADashboardValue?
    @State private var isShowingNotice = false
    private let onOpenDashboardSettings: () -> Void

    /// - Parameter onOpenDashboardSettings: The notice's link to the dashboards' settings was
    ///   tapped; the notice has closed itself.
    public init(host: Host, onOpenDashboardSettings: @escaping () -> Void = {}) {
        self.host = host
        self.onOpenDashboardSettings = onOpenDashboardSettings
    }

    private var isShown: Bool {
        HomeNewOverviewNotice.shows(
            home: home,
            isRunning: host.coreState == .running,
            onboardedVersion: onboardedVersion,
            panels: panels
        )
    }

    public var body: some View {
        VStack(spacing: .zero) {
            if isShown {
                HStack(spacing: DesignSystem.Spaces.one) {
                    MaterialDesignIconsImage(icon: .homeAssistantIcon, size: 24)
                    Text(strings.bannerMessage)
                        .haFont(.system(size: 14, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button {
                        isShowingNotice = true
                    } label: {
                        // The frontend's small filled button, on the banner's colour.
                        Text(strings.bannerLearnMore)
                            .haFont(.system(size: 14, weight: .medium))
                            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                            .frame(minHeight: 32)
                            .background(Color.white.opacity(0.24), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, DesignSystem.Spaces.two)
                .padding(.vertical, DesignSystem.Spaces.one)
                // Under the bar, as the frontend's is: its colour stays out of the bar's own room.
                .background(Color.haPrimary, ignoresSafeAreaEdges: [])
            }
        }
        .sheet(isPresented: $isShowingNotice) {
            DashboardNewOverviewSheet(onOpenDashboardSettings: onOpenDashboardSettings) {
                Task {
                    await dismissNotice()
                }
            }
            .environment(\.homeEditingStrings, strings)
        }
        .task {
            await load()
        }
    }

    private func load() async {
        async let homeAnswer = host.homeEditing(.systemData(.home))
        async let coreAnswer = host.homeEditing(.systemData(.core))
        async let panelsAnswer = host.homeEditing(.panels)
        let (home, core, panels) = await (homeAnswer, coreAnswer, panelsAnswer)
        // Without the panels or what onboarding left, nothing says the overview is new here.
        guard case let .success(home) = home, case let .success(core) = core, case let .success(panels) = panels else {
            return
        }
        onboardedVersion = core["value"]?["onboarded_version"]?.stringValue
        self.panels = panels
        self.home = home["value"] ?? .null
    }

    /// `_learnMore`'s `dismiss`: the banner goes at once, and that the notice was read is saved.
    private func dismissNotice() async {
        guard let home, home["welcome_banner_dismissed"]?.boolValue != true else {
            return
        }
        self.home = HomeNewOverviewNotice.dismissed(home)
        host.context.feedback(.tap)
        // All of the home's settings are saved at once: what was changed since the banner came is read first.
        guard case let .success(answer) = await host.homeEditing(.systemData(.home)) else {
            return
        }
        _ = await host.homeEditing(.saveSystemData(
            .home,
            HomeNewOverviewNotice.dismissed(answer["value"] ?? .null)
        ))
    }
}

#Preview {
    DashboardNewOverviewBanner(host: DashboardPanelsPreviewHost())
}
