import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// What stands before the Marketplace until someone accepts that it installs code nobody reviewed
/// (`ha-marketplace-warning`).
struct MarketplaceWarningView: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    let onGoBack: () -> Void
    /// Accepts it: what went wrong, `nil` once it is accepted.
    let onAccept: () async -> MarketplaceServerError?

    @State private var isUnderstood = false
    @State private var isAccepting = false
    @State private var error: String?

    private var risks: [(icon: MaterialDesignIcons, text: String)] {
        [
            (.shieldKeyOutlineIcon, strings.warningRisksAccess),
            (.webIcon, strings.warningRisksInternet),
            (.databaseExportOutlineIcon, strings.warningRisksData),
            (.alertOctagonOutlineIcon, strings.warningRisksStability),
        ]
    }

    private var steps: [(symbol: SFSymbol, text: String)] {
        [
            (._1Circle, strings.warningMindfulRead),
            (._2Circle, strings.warningMindfulMonitor),
            (._3Circle, strings.warningMindfulUninstall),
        ]
    }

    var body: some View {
        HAInsetList {
            Section {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    MaterialDesignIconsImage(icon: .alertOutlineIcon, size: 40)
                        .foregroundStyle(Color.haWarningColor)
                        .accessibilityHidden(true)
                    Text(strings.warningTitle)
                        .haFont(.title2.bold())
                        .haTextStyle(.primary)
                        .accessibilityAddTraits(.isHeader)
                    Text(strings.warningIntro)
                        .haFont(.body)
                        .haTextStyle(.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Section {
                ForEach(risks, id: \.text) { risk in
                    point(risk.text) {
                        MaterialDesignIconsImage(icon: risk.icon, size: 24)
                            .foregroundStyle(Color.haWarningColor)
                    }
                }
            } header: {
                MarketplaceListHeader(title: strings.warningRisksTitle)
            }
            Section {
                ForEach(steps, id: \.text) { step in
                    point(step.text) {
                        Image(systemSymbol: step.symbol)
                            .haTextStyle(.secondary)
                    }
                }
            } header: {
                MarketplaceListHeader(title: strings.warningMindfulTitle)
            }
            Section {
                if let error {
                    MarketplaceNoticeRow(error, kind: .error)
                }
                Toggle(strings.warningUnderstand, isOn: $isUnderstood)
                    .disabled(isAccepting)
                Button {
                    Task { await accept() }
                } label: {
                    HStack {
                        Text(strings.warningContinue)
                        if isAccepting {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(!isUnderstood || isAccepting)
                Button(strings.warningGoBack, action: onGoBack)
            }
            .haFont(.body)
        }
    }

    private func point(_ text: String, @ViewBuilder mark: () -> some View) -> some View {
        Label {
            Text(text)
                .haFont(.body)
                .haTextStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            mark()
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private func accept() async {
        isAccepting = true
        error = nil
        if let failure = await onAccept() {
            error = strings.text(of: failure)
        }
        isAccepting = false
    }
}

#Preview {
    NavigationStack {
        MarketplaceWarningView {} onAccept: { nil }
            .navigationTitle("Marketplace")
    }
}
