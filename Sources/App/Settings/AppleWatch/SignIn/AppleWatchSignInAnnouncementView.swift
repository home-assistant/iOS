import Shared
import SwiftUI

/// Tells someone who already uses the watch app that it needs a sign-in of its own now.
struct AppleWatchSignInAnnouncementView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isScanning = false

    private typealias Strings = L10n.Settings.AppleWatch.SignIn

    var body: some View {
        ScrollView {
            VStack(spacing: DesignSystem.Spaces.three) {
                MaterialDesignIconsImage(icon: .watchVariantIcon, size: 64)
                    .foregroundStyle(Color.haPrimary)
                    .accessibilityHidden(true)
                Text(Strings.Announcement.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                Text(Strings.Announcement.message)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(spacing: DesignSystem.Spaces.two) {
                            Text((index + 1).formatted())
                                .font(.footnote.bold())
                                .foregroundStyle(Color.haPrimary)
                                .frame(width: 28, height: 28)
                                .background(Color.haPrimary.opacity(0.12), in: Circle())
                            Text(step)
                            Spacer(minLength: .zero)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .background(
                    Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.three)
                )
            }
            .padding(.horizontal, DesignSystem.Spaces.three)
            .padding(.top, DesignSystem.Spaces.six)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: DesignSystem.Spaces.one) {
                Button(Strings.scan) { isScanning = true }
                    .buttonStyle(.primaryButton)
                    .appleWatchSignInFlow(isScanning: $isScanning) { dismiss() }
                Button(Strings.later) { dismiss() }
                    .buttonStyle(.linkButton)
            }
            .padding(DesignSystem.Spaces.two)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private var steps: [String] {
        [Strings.Announcement.stepOpen, Strings.Announcement.stepScan, Strings.Announcement.stepLogin]
    }
}

#Preview {
    AppleWatchSignInAnnouncementView()
}
