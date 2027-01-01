import HADashboardUIKit
import SwiftUI

/// What Home Assistant Cloud is, for someone who is not signed in (`cloud-start`): what it is
/// for, what it brings, and the ways in.
struct DashboardCloudStartView: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    let onRegister: () -> Void
    let onSignIn: () -> Void

    private enum Constants {
        static var tileSize: CGFloat { 40 }
        static var iconSize: CGFloat { 24 }
        static var tintOpacity: CGFloat { 0.2 }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(cloud.heroTitle)
                        .font(DesignSystem.Font.title.bold())
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(cloud.heroLead)
                        .font(DesignSystem.Font.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HACard {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        ForEach(CloudStartFeature.allCases, id: \.self) { feature in
                            featureRow(feature)
                        }
                    }
                    .padding(DesignSystem.Spaces.two)
                }
                VStack(spacing: DesignSystem.Spaces.one) {
                    Button(action: onRegister) {
                        Text(cloud.registerHeadline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)
                    Button(cloud.signIn, action: onSignIn)
                        .buttonStyle(.haCompact(.brand, appearance: .plain))
                    Text(cloud.trialNote)
                        .font(DesignSystem.Font.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                HAMarkdownText(cloud.partnerNote)
                    .font(DesignSystem.Font.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func featureRow(_ feature: CloudStartFeature) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
            MaterialDesignIconsImage(icon: icon(of: feature), size: Constants.iconSize)
                .foregroundStyle(tint(of: feature))
                .frame(width: Constants.tileSize, height: Constants.tileSize)
                .background(tint(of: feature).opacity(Constants.tintOpacity))
                .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(strings.cloud.featureTitle(feature))
                    .font(DesignSystem.Font.headline)
                Text(strings.cloud.featureBody(feature))
                    .font(DesignSystem.Font.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func icon(of feature: CloudStartFeature) -> MaterialDesignIcons {
        switch feature {
        case .support: .handHeartIcon
        case .remote: .earthIcon
        case .backup: .backupRestoreIcon
        case .voiceControl: .microphoneMessageIcon
        case .voiceQuality: .microphoneIcon
        case .companion: .cellphoneIcon
        }
    }

    /// The frontend's `--red-color`, `--blue-color`… of each feature.
    private func tint(of feature: CloudStartFeature) -> Color {
        switch feature {
        case .support: .red
        case .remote: .blue
        case .backup: .green
        case .voiceControl: .cyan
        case .voiceQuality: .purple
        case .companion: .haPrimary
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudStartView(onRegister: {}, onSignIn: {})
    }
}
